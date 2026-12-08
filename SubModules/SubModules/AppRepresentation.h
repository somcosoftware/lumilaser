#pragma once

class HumanViewController;
class ParametersManager;
class HistoryManager;
class WindowManager;
class StateController;


class AppRepresentation {
    explicit AppRepresentation();
    explicit AppRepresentation(const AppRepresentation&) = delete;
    AppRepresentation& operator=(const AppRepresentation&) = delete;

public:
    ParametersManager* parametersManager;
    HistoryManager* historyManager;
    WindowManager* windowManager;
    StateController* stateController;
    HumanViewController* humanViewController;

    static AppRepresentation* getInstance();
    ~AppRepresentation();
};
