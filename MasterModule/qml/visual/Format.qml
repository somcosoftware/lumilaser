pragma Singleton
import QtQml

QtObject {
  // 75 -> "1:15"
  function minutesSeconds(seconds) {
    return Math.floor(seconds / 60) + ":" + String(seconds % 60).padStart(2, "0");
  }

  // 3.25 -> 3.3, 3 -> 3
  function oneDecimal(value) {
    return Math.round(value * 10) / 10;
  }
}
