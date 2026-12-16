/*
  SuperCollider startup: boots scsynth + SuperDirt for TidalCycles.

  Loaded by the small loader that scripts/install.ps1 (Windows) or
  scripts/install.sh (Linux) writes to SuperCollider's user config folder,
  so this file in the repo is the single source of truth.

  Windows: audio device is picked automatically (first match wins):
    1. ASIO audio interface (MOTU M4, Focusrite, ...)  -> low latency
    2. Onboard output via WASAPI (Sennheiser HD 560 S on the rear jack)
    To see every device name:  ServerOptions.devices.do(_.postln);
  Linux: scsynth runs as a JACK client on PipeWire; the device, sample rate and
    buffer size come from PipeWire (route with qpwgraph if needed).
*/
var repoDir = thisProcess.nowExecutingPath.dirname.dirname;   // repo root

if(thisProcess.platform.name == \windows) {
    var devices = ServerOptions.devices;
    var find = { |patterns|
        var found;
        patterns.do { |p| found = found ?? { devices.detect { |name| name.containsi(p) } } };
        found
    };
    var asio = find.([ "ASIO : MOTU", "ASIO : Focusrite", "ASIO : Audient", "ASIO : SSL" ]);

    if(asio.notNil) {
        s.options.device = asio;               // one ASIO driver handles in + out
        s.options.sampleRate = 48000;          // ASIO: the driver switches to this rate
        "*** Audio: % (ASIO)".format(asio).postln;
    } {
        s.options.sampleRate = nil;            // WASAPI: must use the device's own rate
        s.options.inDevice = find.([ "Windows WASAPI : Mikrofon", "Windows WASAPI : Microphone" ]);
        s.options.outDevice = find.([ "Windows WASAPI : Lautsprecher (High Definition Audio Device)" ]);
        "*** Audio: % -> % (WASAPI fallback)".format(s.options.inDevice, s.options.outDevice).postln;
    };
} {
    "*** Audio: JACK via PipeWire (%)".format(thisProcess.platform.name).postln;
};

s.options.numBuffers = 1024 * 256;         // room for lots of samples
s.options.memSize = 8192 * 32;             // RAM for delays/reverbs
s.options.numWireBufs = 128;
s.options.maxNodes = 1024 * 32;
s.options.numOutputBusChannels = 2;        // stereo out (M4 has 4: raise to 4 for split outputs)
s.options.numInputBusChannels = 2;         // inputs 1+2 -> bass via Katana XLR out, mic

s.latency = 0.3;                           // raise if Tidal posts "late" messages

s.reboot {
    s.waitForBoot {
        ~dirt.stop;
        ~dirt = SuperDirt(2, s);
        ~dirt.loadSoundFiles;                                  // default Dirt-Samples
        if(PathName(repoDir +/+ "samples").folders.notEmpty) {
            ~dirt.loadSoundFiles(repoDir +/+ "samples/*");     // own samples: samples/<name>/*.wav
        };
        s.sync;

        // Own SynthDefs: every .scd file in supercollider/synthdefs/
        (repoDir +/+ "supercollider/synthdefs/*.scd").pathMatch.do { |f| f.load };
        s.sync;

        ~dirt.start(57120, 0 ! 12);                            // 12 orbits = d1..d12
        12.do { |i| currentEnvironment[("d" ++ (i + 1)).asSymbol] = ~dirt.orbits[i] };

        // Master limiter after everything SuperDirt plays, so stacked synths don't clip.
        // Re-created after Ctrl+. via ServerTree. Overall level: ~dirt.orbits.do { |o| o.amp = 0.25 };
        SynthDef(\masterLimiter, { |level = 0.9|
            ReplaceOut.ar(0, Limiter.ar(In.ar(0, 2), level, 0.01))
        }).add;
        s.sync;
        if(~startLimiter.notNil) { ServerTree.remove(~startLimiter, s) };   // re-run of this file
        ~startLimiter = {
            if(~limiter.notNil and: { ~limiter.isPlaying }) { ~limiter.free };
            ~limiter = Synth.tail(RootNode(s), \masterLimiter).register;
        };
        ~startLimiter.value;
        ServerTree.add(~startLimiter, s);

        "*** SuperDirt ready for Tidal on port 57120 ***".postln;
    };
};
