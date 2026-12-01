:set -fno-warn-orphans -Wno-type-defaults -XMultiParamTypeClasses -XOverloadedStrings
:set prompt ""

-- Import all the boot functions and aliases.
import Sound.Tidal.Boot

default (Rational, Integer, Double, Pattern String)

-- Tidal stream: sends OSC to SuperDirt on 127.0.0.1:57120 (see supercollider/startup.scd).
tidalInst <- mkTidal

-- Lower-latency variant (try once the audio interface runs on ASIO):
-- tidalInst <- mkTidalWith [(superdirtTarget { oLatency = 0.05 }, [superdirtShape])] defaultConfig

-- This orphan instance makes the boot aliases work. It has to go after 'tidalInst'.
instance Tidally where tidal = tidalInst

-- Sync tempo with other apps/people (Ableton Live, other Tidal users) via Ableton Link:
-- enableLink

-- Own aliases ----------------------------------------------------------------
-- fastsquizzed pat = fast 2 $ pat # squiz 1.5
