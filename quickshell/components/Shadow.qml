import QtQuick
import QtQuick.Effects
import qs.themes

MultiEffect {
  shadowEnabled: true
  shadowColor: Theme.shadow
  shadowBlur: 1.0
  blurMax: Theme.shadowSize
  shadowVerticalOffset: Theme.shadowOffset
  autoPaddingEnabled: true
}
