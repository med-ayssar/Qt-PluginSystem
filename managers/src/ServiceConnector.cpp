#include "ServiceConnector.h"

#include <AsyncNats/client.h>

#include <spdlog/spdlog.h>

#include <atomic>
#include <cstdlib>
#include <string>
#include <utility>

namespace {

auto kindName(AsyncNats::ErrorKind kind) -> const char* {
  switch (kind) {
    case AsyncNats::ErrorKind::unreachable:
      return "unreachable";
    case AsyncNats::ErrorKind::interrupted:
      return "interrupted";
    case AsyncNats::ErrorKind::closed:
      return "closed";
    case AsyncNats::ErrorKind::signal:
      return "signal";
    case AsyncNats::ErrorKind::other:
      return "other";
  }
  return "other";
}

auto natsUrl() -> std::string {
  const char* env = std::getenv("NATS_URL");
  if (env != nullptr && env[0] != '\0') {
    return env;
  }
  return "nats://127.0.0.1:4222";
}

}  // namespace

struct ServiceConnector::State {
  std::string url = natsUrl();
  AsyncNats::Client client;
  std::atomic<bool> stopping{false};
  std::atomic<bool> connected{false};
};

ServiceConnector::ServiceConnector() : state_(std::make_shared<State>()) {}

ServiceConnector::~ServiceConnector() = default;

auto ServiceConnector::start() -> boost::cobalt::task<void> {
  auto state = state_;
  if (state->stopping.load()) {
    co_return;
  }

  spdlog::info("connecting to {}", state->url);
  try {
    auto client = co_await AsyncNats::connect(state->url);
    if (state->stopping.load()) {
      co_await client.close();
      co_return;
    }
    state->client = std::move(client);
    state->connected.store(true);
    spdlog::info("connected to {}", state->url);
  } catch (const AsyncNats::Error& error) {
    spdlog::error("NATS connect failed ({}): {}", kindName(error.kind()), error.what());
  } catch (const std::exception& error) {
    spdlog::error("NATS connect failed: {}", error.what());
  }
}

void ServiceConnector::requestStop() { state_->stopping.store(true); }

auto ServiceConnector::stop() -> boost::cobalt::task<void> {
  auto state = state_;
  state->stopping.store(true);
  if (!state->connected.exchange(false)) {
    co_return;
  }
  try {
    co_await state->client.close();
  } catch (const std::exception& error) {
    spdlog::error("NATS disconnect failed: {}", error.what());
  }
}
