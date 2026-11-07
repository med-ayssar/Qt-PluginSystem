import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import MyApp

ApplicationWindow {
  id: window
  visible: true
  title: "Plugin Systems"
  leftPadding: 0
  color: "#000000"
  minimumWidth: 800
  minimumHeight: 400
  visibility: Window.FullScreen

  Rectangle {
    anchors.fill: parent
    color: "#000000"
  }

  StackView {
    id: stackView
    anchors.fill: parent
    initialItem: loginPage
    pushExit: Transition {
      NumberAnimation { property: "opacity"; to: 0; duration: 180 }
    }
    pushEnter: Transition {
      NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 220 }
    }
    popExit: Transition {
      NumberAnimation { property: "opacity"; to: 0; duration: 180 }
    }
    popEnter: Transition {
      NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 220 }
    }
    replaceExit: Transition {
      NumberAnimation { property: "opacity"; to: 0; duration: 220 }
    }
    replaceEnter: Transition {
      NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 280 }
    }
  }

  Connections {
    target: loginPage
  }

  // Login Page
  Component {
    id: loginPage
    Login {
      authIsReady: function (name, letter) {
        stackView.push(loadingPage, {
          operatorName: name,
          operatorLetter: letter
        })
      }
    }
  }

  Component {
    id: loadingPage
    LoadingModules {
      onFinished: (name, letter, gridPhase) => {
        stackView.replace(mainPage, {
          name: name,
          letter: letter,
          gridPhase: gridPhase
        })
      }
    }
  }

  // Main Page Component
  Component {
    id: mainPage
    MainPage {
      onLogout: Qt.callLater(window.showLogin)
    }
  }

  function showLogin() {
    const login = stackView.depth > 0 ? stackView.get(0) : null
    if (login)
      login.opacity = 1
    if (stackView.depth > 1)
      stackView.pop(login, StackView.Immediate)
    else
      stackView.replace(loginPage, {}, StackView.Immediate)
    if (stackView.currentItem)
      stackView.currentItem.opacity = 1
  }
}
