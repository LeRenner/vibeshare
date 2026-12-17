export function createAudioMixer() {
  const Context = window.AudioContext ?? window.webkitAudioContext;
  if (!Context) return null;
  let context;
  try {
    context = new Context();
    const destination = context.createMediaStreamDestination();
    const gains = new Map();
    return {
      // Start this during the share button's user gesture.
      ready: context.resume().then(() => true, () => false),
      track: destination.stream.getAudioTracks()[0],
      connect(input, track) {
        const source = context.createMediaStreamSource(new MediaStream([track]));
        const gain = context.createGain();
        source.connect(gain).connect(destination);
        gains.set(input, gain);
      },
      setLevels(levels) {
        // Reserve headroom for a full-scale signal on each active input.
        const time = context.currentTime;
        for (const [input, node] of gains) {
          node.gain.setTargetAtTime(levels[input] / gains.size, time, 0.015);
        }
      },
      close() {
        destination.stream.getTracks().forEach((track) => track.stop());
        context.close().catch(() => {});
      },
    };
  } catch {
    context?.close().catch(() => {});
    return null;
  }
}
