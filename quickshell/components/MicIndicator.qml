import qs.services
import qs.themes

StatusIndicator {
  shown: Microphone.active
  icon: Microphone.muted ? "mic_off" : "mic"
  hoverIcon: Microphone.muted ? "mic" : "mic_off"
  color: Microphone.muted ? Theme.fgDim : Theme.red
  onClicked: Microphone.toggleMute()
}
