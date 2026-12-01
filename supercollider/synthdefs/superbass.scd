// Example custom synth, playable from Tidal:  d1 $ n "c2 ~ e2 g2" # s "superbass" # cutoff 800
// Every .scd file in this folder is loaded at boot (see ../startup.scd).
(
SynthDef(\superbass, { |out, sustain = 0.5, pan, freq = 110, cutoff = 1200, resonance = 0.2, accelerate|
    var env = EnvGen.ar(Env.perc(0.005, sustain, 1, -3), doneAction: 2);
    var sweep = freq * Line.kr(1, 1 + accelerate, sustain);
    var sig = Mix([ Saw.ar(sweep), Pulse.ar(sweep * 0.5, 0.4) * 0.6, SinOsc.ar(sweep * 0.5) ]);
    sig = RLPF.ar(sig, (cutoff * env.linlin(0, 1, 0.5, 2)).clip(40, 18000), resonance.linlin(0, 1, 1, 0.1));
    sig = (sig * 1.5).tanh * env * 0.4;
    OffsetOut.ar(out, DirtPan.ar(sig, ~dirt.numChannels, pan, env));
}).add;
);
