# VibeShare on Pudim

NeuPudimnetes manages the `vibeshare` Argo CD application and its namespace.
Cloudflare Tunnel serves `https://share.pudim.xyz`. Traefik sends `/rtc` to
LiveKit and the other paths to VibeShare. The existing public watch links work
without a separate media hostname.

The browser tries direct WebRTC with STUN first. If peer-to-peer fails, VibeShare
switches to LiveKit, whose embedded TURN listener is reachable at
`turn:home.pudim.xyz:12000?transport=udp`. Keep `home.pudim.xyz` DNS-only in
Cloudflare and forward WAN UDP 12000 to LeServer on the same port. LiveKit's
media and relay ports stay inside its pod. Its TURN credentials are scoped to
LiveKit participant sessions, and the browser's media uses WebRTC encryption.

LiveKit v1.14.0 normally advertises its RTC node IP as the UDP TURN host. The
[patch](livekit-turn-domain.patch) makes it use the configured TURN domain, so
the pod IP stays internal and the public endpoint follows Pudim's DDNS record.
Check this behavior when updating LiveKit. The embedded relay needs a single
public UDP forward. Viewers on networks that block outbound UDP can use direct
WebRTC where available.

Build from the fork root with Docker authenticated to Zot:

```sh
docker build --platform linux/amd64 -t registry.internal.pudim.xyz/lerenner/vibeshare:pod-1 .
docker build --platform linux/amd64 -f deploy/pudim/livekit.Dockerfile -t registry.internal.pudim.xyz/lerenner/vibeshare-livekit:v1.14.0-pudim.1 .
```

Push the images with new tags for subsequent builds and update the image
digests in NeuPudimnetes. Its SOPS-managed API secret is shared by VibeShare
and LiveKit. All active rooms are in memory and end when VibeShare restarts.
