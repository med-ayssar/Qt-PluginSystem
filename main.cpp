#include "Application.h"
#include "ServiceConnector.h"

#include <AsyncNats.h>
#include <AsyncNats/eventloop/EventLoop.h>
#include <AsyncNats/eventloop/NatsEventLoop.h>

#include <boost/asio/associated_executor.hpp>
#include <boost/asio/post.hpp>
#include <boost/cobalt/op.hpp>
#include <boost/cobalt/spawn.hpp>
#include <spdlog/spdlog.h>

#include <atomic>
#include <functional>
#include <memory>
#include <mutex>
#include <string>
#include <thread>
#include <utility>
#include <vector>

namespace {

struct ConnectGate {
  std::mutex mutex;
  bool done = false;
  std::function<void()> resume;
};

struct StopGate {
  std::mutex mutex;
  bool stop = false;
  std::function<void()> resume;
};

StopGate stopGate;
std::thread natsRuntime;
std::atomic<int> natsRuntimeError{0};
std::vector<std::string> natsArgs;
std::vector<char*> natsArgv;

template <typename Token>
auto asyncWaitConnect(std::shared_ptr<ConnectGate> gate, Token&& token) {
  return boost::asio::async_initiate<Token, void()>(
      [gate](auto handler) {
        auto executor = boost::asio::get_associated_executor(handler);
        auto completion = std::make_shared<decltype(handler)>(std::move(handler));
        auto fire = [completion, executor] {
          boost::asio::post(executor, [completion]() mutable { std::move(*completion)(); });
        };
        bool ready = false;
        {
          std::lock_guard lock(gate->mutex);
          if (gate->done) {
            ready = true;
          } else {
            gate->resume = std::move(fire);
          }
        }
        if (ready) {
          fire();
        }
      },
      token);
}

template <typename Token>
auto asyncWaitQuit(Token&& token) {
  return boost::asio::async_initiate<Token, void()>(
      [](auto handler) {
        auto executor = boost::asio::get_associated_executor(handler);
        auto completion = std::make_shared<decltype(handler)>(std::move(handler));
        auto fire = [completion, executor] {
          boost::asio::post(executor, [completion]() mutable { std::move(*completion)(); });
        };
        bool ready = false;
        {
          std::lock_guard lock(stopGate.mutex);
          if (stopGate.stop) {
            ready = true;
          } else {
            stopGate.resume = std::move(fire);
          }
        }
        if (ready) {
          fire();
        }
      },
      token);
}

void requestCoMainReturn() {
  std::function<void()> resume;
  {
    std::lock_guard lock(stopGate.mutex);
    stopGate.stop = true;
    resume = std::move(stopGate.resume);
  }
  if (resume) {
    resume();
  }
}

void startNatsRuntime(int argc, char** argv) {
  natsArgs.assign(argv, argv + argc);
  natsArgv.clear();
  natsArgv.reserve(natsArgs.size());
  for (auto& arg : natsArgs) {
    natsArgv.push_back(arg.data());
  }

  natsRuntime = std::thread([argc] {
    try {
      AsyncNats::EventLoop loop;
      loop.setup();
      loop.run(argc, natsArgv.data());
    } catch (const std::exception& error) {
      spdlog::error("NATS runtime failed: {}", error.what());
      natsRuntimeError.store(1);
      requestQtQuit();
    }
  });
}

void stopNatsRuntime() {
  requestCoMainReturn();
  if (natsRuntime.joinable()) {
    natsRuntime.join();
  }
}

}  // namespace

// Connects to NATS and waits until the Qt window closes. EventLoop::run
// blocks on this task, so it stays on the NATS thread.
auto co_main(int /*argc*/, char** /*argv*/) -> AsyncNats::Main {
  AsyncNats::onError([](AsyncNats::Error failure) -> boost::cobalt::task<void> {
    spdlog::error("NATS: {}", failure.what());
    if (failure.kind() == AsyncNats::ErrorKind::signal) {
      requestQtQuit();
    }
    co_return;
  });

  auto services = std::make_shared<ServiceConnector>();
  auto gate = std::make_shared<ConnectGate>();
  auto executor = AsyncNats::AsyncNatsEventLoop::executor();
  boost::cobalt::spawn(executor, services->start(), [gate, executor](std::exception_ptr) {
    std::function<void()> resume;
    {
      std::lock_guard lock(gate->mutex);
      gate->done = true;
      resume = std::move(gate->resume);
    }
    if (resume) {
      boost::asio::post(executor, std::move(resume));
    }
  });

  co_await asyncWaitQuit(boost::cobalt::use_op);
  services->requestStop();
  co_await asyncWaitConnect(gate, boost::cobalt::use_op);
  co_await services->stop();
  co_return 0;
}

auto main(int argc, char* argv[]) -> int {
  const int code = runQtApplication(argc, argv, startNatsRuntime, stopNatsRuntime);
  if (code != 0) {
    return code;
  }
  return natsRuntimeError.load() == 0 ? 0 : 1;
}
