import qs.services

StatusIndicator {
  shown: ScreenShare.active
  icon: "fiber_manual_record"
  hoverIcon: "stop"
  hoverFill: false
  onClicked: ScreenShare.focusSharer()
}
