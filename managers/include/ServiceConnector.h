#pragma once

#include <boost/cobalt/task.hpp>

#include <memory>

// Starts the AsyncNats runtime connection. A down server is logged and does
// not throw out of start(); the caller still runs the application.
class ServiceConnector {
 public:
  ServiceConnector();
  ~ServiceConnector();

  ServiceConnector(const ServiceConnector&) = delete;
  auto operator=(const ServiceConnector&) -> ServiceConnector& = delete;

  auto start() -> boost::cobalt::task<void>;
  void requestStop();
  auto stop() -> boost::cobalt::task<void>;

 private:
  struct State;
  std::shared_ptr<State> state_;
};
