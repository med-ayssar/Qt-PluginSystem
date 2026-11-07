#pragma once

// Called after QGuiApplication exists and before app.exec().
using StartNatsRuntime = void (*)(int argc, char** argv);
// Called after app.exec() returns, while QGuiApplication is still alive.
using StopNatsRuntime = void (*)();

int runQtApplication(int argc, char** argv, StartNatsRuntime startNats, StopNatsRuntime stopNats);
void requestQtQuit();
