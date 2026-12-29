import ApiPackage

struct ObjectProperty: Identifiable {
    let id: String
    let value: String

    init<T>(_ name: String, _ value: T) {
        id = name
        self.value = String(describing: value)
    }

    init<T>(_ name: String, _ value: T?) {
        id = name
        self.value = value.map { String(describing: $0) } ?? "—"
    }

    init(_ name: String, _ value: [String]) {
        id = name
        self.value = value.joined(separator: ", ")
    }
}

// Read through public getters so Observation tracks changes while the inspector is open.
@MainActor
protocol InspectableObject {
    var inspectorID: String { get }
    var inspectorTitle: String { get }
    var inspectorProperties: [ObjectProperty] { get }
}

extension InspectableObject {
    var inspectorID: String { String(describing: Self.self) }
}

extension Radio: InspectableObject {
    var inspectorID: String { String(describing: id) }
    var inspectorTitle: String { "Radio \(packet.nickname)" }

    var inspectorProperties: [ObjectProperty] {
        [
            ObjectProperty("addressType", addressType),
            ObjectProperty("alpha", alpha),
            ObjectProperty("antList", antList),
            ObjectProperty("atuPresent", atuPresent),
            ObjectProperty("autoSave", autoSave),
            ObjectProperty("availablePanadapters", availablePanadapters),
            ObjectProperty("availableSlices", availableSlices),
            ObjectProperty("backlight", backlight),
            ObjectProperty("bandPersistenceEnabled", bandPersistenceEnabled),
            ObjectProperty("binauralRxEnabled", binauralRxEnabled),
            ObjectProperty("calFreq", calFreq),
            ObjectProperty("callsign", callsign),
            ObjectProperty("chassisSerial", chassisSerial),
            ObjectProperty("cwDecodeAvailable", cwDecodeAvailable),
            ObjectProperty("daxIqAvailable", daxIqAvailable),
            ObjectProperty("daxIqCapacity", daxIqCapacity),
            ObjectProperty("debugFakePaOvertemp", debugFakePaOvertemp),
            ObjectProperty("debugFakePaSwrFault", debugFakePaSwrFault),
            ObjectProperty("discoveryData", discoveryData),
            ObjectProperty("diversityAllowed", diversityAllowed),
            ObjectProperty("dns", dns),
            ObjectProperty("enforcePrivateIpEnabled", enforcePrivateIpEnabled),
            ObjectProperty("extPresent", extPresent),
            ObjectProperty("externalPaAllowed", externalPaAllowed),
            ObjectProperty("filterCwAutoEnabled", filterCwAutoEnabled),
            ObjectProperty("filterCwLevel", filterCwLevel),
            ObjectProperty("filterDigitalAutoEnabled", filterDigitalAutoEnabled),
            ObjectProperty("filterDigitalLevel", filterDigitalLevel),
            ObjectProperty("filterVoiceAutoEnabled", filterVoiceAutoEnabled),
            ObjectProperty("filterVoiceLevel", filterVoiceLevel),
            ObjectProperty("flexControlEnabled", flexControlEnabled),
            ObjectProperty("fpgaMbVersion", fpgaMbVersion),
            ObjectProperty("freqErrorPpb", freqErrorPpb),
            ObjectProperty("frontSpeakerMute", frontSpeakerMute),
            ObjectProperty("fullDuplexEnabled", fullDuplexEnabled),
            ObjectProperty("gateway", gateway),
            ObjectProperty("gnssPresent", gnssPresent),
            ObjectProperty("gpsPresent", gpsPresent),
            ObjectProperty("gpsdoPresent", gpsdoPresent),
            ObjectProperty("guiClients", guiClients.map(\.station)),
            ObjectProperty("headphoneGain", headphoneGain),
            ObjectProperty("headphoneMute", headphoneMute),
            ObjectProperty("iaruRegion", iaruRegion),
            ObjectProperty("id", id),
            ObjectProperty("intervalLast", intervalLast),
            ObjectProperty("intervalPeak", intervalPeak),
            ObjectProperty("ipAddress", ipAddress),
            ObjectProperty("lastSeen", lastSeen),
            ObjectProperty("lineoutGain", lineoutGain),
            ObjectProperty("lineoutMute", lineoutMute),
            ObjectProperty("localPtt", localPtt),
            ObjectProperty("location", location),
            ObjectProperty("locked", locked),
            ObjectProperty("lowLatencyDigital", lowLatencyDigital),
            ObjectProperty("macAddress", macAddress),
            ObjectProperty("maxInternalPaPower", maxInternalPaPower),
            ObjectProperty("micList", micList),
            ObjectProperty("mox", mox),
            ObjectProperty("multiflexEnabled", multiflexEnabled),
            ObjectProperty("muteLocalAudio", muteLocalAudio),
            ObjectProperty("name", name),
            ObjectProperty("netmask", netmask),
            ObjectProperty("numberOfScus", numberOfScus),
            ObjectProperty("numberOfSlices", numberOfSlices),
            ObjectProperty("numberOfTx", numberOfTx),
            ObjectProperty("oscillator", oscillator),
            ObjectProperty("packet", packet),
            ObjectProperty("picDecpuVersion", picDecpuVersion),
            ObjectProperty("pingerEnabled", pingerEnabled),
            ObjectProperty("program", program),
            ObjectProperty("psocMbPa100Version", psocMbPa100Version),
            ObjectProperty("psocMbtrxVersion", psocMbtrxVersion),
            ObjectProperty("radioAuthenticated", radioAuthenticated),
            ObjectProperty("radioModel", radioModel),
            ObjectProperty("radioOptions", radioOptions),
            ObjectProperty("radioScreenSaver", radioScreenSaver),
            ObjectProperty("region", region),
            ObjectProperty("regionList", regionList),
            ObjectProperty("remoteOnEnabled", remoteOnEnabled),
            ObjectProperty("rfGainList", rfGainList),
            ObjectProperty("rttyMark", rttyMark),
            ObjectProperty("serverConnected", serverConnected),
            ObjectProperty("setting", setting),
            ObjectProperty("sliceList", sliceList),
            ObjectProperty("smartSdrMB", smartSdrMB),
            ObjectProperty("snapTuneEnabled", snapTuneEnabled),
            ObjectProperty("softwareVersion", softwareVersion),
            ObjectProperty("startCalibration", startCalibration),
            ObjectProperty("state", state),
            ObjectProperty("staticGateway", staticGateway),
            ObjectProperty("staticIp", staticIp),
            ObjectProperty("staticMask", staticMask),
            ObjectProperty("station", station),
            ObjectProperty("tcxoPresent", tcxoPresent),
            ObjectProperty("tnfsEnabled", tnfsEnabled),
            ObjectProperty("toneBurst1750", toneBurst1750),
            ObjectProperty("uptime", uptime),
        ]
    }
}

extension GuiClient: InspectableObject {
    var inspectorID: String { String(describing: id) }
    var inspectorTitle: String { "Station \(station) (\(handle))" }

    var inspectorProperties: [ObjectProperty] {
        [
            ObjectProperty("available", available),
            ObjectProperty("clientId", clientId),
            ObjectProperty("handle", handle),
            ObjectProperty("host", host),
            ObjectProperty("id", id),
            ObjectProperty("ip", ip),
            ObjectProperty("program", program),
            ObjectProperty("pttEnabled", pttEnabled),
            ObjectProperty("station", station),
        ]
    }
}

extension Panadapter: InspectableObject {
    var inspectorID: String { String(describing: id) }
    var inspectorTitle: String { "Panadapter \(id.hex)" }

    var inspectorProperties: [ObjectProperty] {
        [
            ObjectProperty("antList", antList),
            ObjectProperty("average", average),
            ObjectProperty("band", band),
            ObjectProperty("bandZoomEnabled", bandZoomEnabled),
            ObjectProperty("bandwidth", bandwidth),
            ObjectProperty("center", center),
            ObjectProperty("clientHandle", clientHandle.hex),
            ObjectProperty("daxIqChannel", daxIqChannel),
            ObjectProperty("daxIqChoices", daxIqChoices),
            ObjectProperty("dbmValues", dbmValues.map { "\($0.label) (\($0.id), \($0.value), \($0.lineCount))" }.joined(separator: ", ")),
            ObjectProperty("fillLevel", fillLevel),
            ObjectProperty("fps", fps),
            ObjectProperty("freqLegends", freqLegends.map { "\($0.id): \($0.value)" }.joined(separator: ", ")),
            ObjectProperty("freqOffset", freqOffset),
            ObjectProperty("id", id.hex),
            ObjectProperty("loggerDisplayEnabled", loggerDisplayEnabled),
            ObjectProperty("loggerDisplayIpAddress", loggerDisplayIpAddress),
            ObjectProperty("loggerDisplayPort", loggerDisplayPort),
            ObjectProperty("loggerDisplayRadioNumber", loggerDisplayRadioNumber),
            ObjectProperty("loopAEnabled", loopAEnabled),
            ObjectProperty("loopBEnabled", loopBEnabled),
            ObjectProperty("maxBw", maxBw),
            ObjectProperty("maxDbm", maxDbm),
            ObjectProperty("minBw", minBw),
            ObjectProperty("minDbm", minDbm),
            ObjectProperty("noiseFloorPosition", noiseFloorPosition),
            ObjectProperty("noiseFloorPositionEnable", noiseFloorPositionEnable),
            ObjectProperty("noiseFloorRange", noiseFloorRange),
            ObjectProperty("preamp", preamp),
            ObjectProperty("rfGain", rfGain),
            ObjectProperty("rfGainHigh", rfGainHigh),
            ObjectProperty("rfGainLow", rfGainLow),
            ObjectProperty("rfGainStep", rfGainStep),
            ObjectProperty("rfGainValues", rfGainValues),
            ObjectProperty("rxAnt", rxAnt),
            ObjectProperty("segmentZoomEnabled", segmentZoomEnabled),
            ObjectProperty("waterfallId", waterfallId.hex),
            ObjectProperty("weightedAverageEnabled", weightedAverageEnabled),
            ObjectProperty("wide", wide),
            ObjectProperty("wnbEnabled", wnbEnabled),
            ObjectProperty("wnbLevel", wnbLevel),
            ObjectProperty("wnbUpdating", wnbUpdating),
            ObjectProperty("xPixels", xPixels),
            ObjectProperty("xvtrLabel", xvtrLabel),
            ObjectProperty("yPixels", yPixels),
        ]
    }
}

extension Waterfall: InspectableObject {
    var inspectorID: String { String(describing: id) }
    var inspectorTitle: String { "Waterfall \(id.hex)" }

    var inspectorProperties: [ObjectProperty] {
        [
            ObjectProperty("autoBlackEnabled", autoBlackEnabled),
            ObjectProperty("autoBlackLevel", autoBlackLevel),
            ObjectProperty("blackLevel", blackLevel),
            ObjectProperty("clientHandle", clientHandle.hex),
            ObjectProperty("colorGain", colorGain),
            ObjectProperty("gradientIndex", gradientIndex),
            ObjectProperty("id", id.hex),
            ObjectProperty("lineDuration", lineDuration),
            ObjectProperty("panadapterId", panadapterId?.hex),
            ObjectProperty("selectedGradient", selectedGradient),
        ]
    }
}

extension Slice: InspectableObject {
    var inspectorID: String { String(describing: id) }
  var inspectorTitle: String { "Slice \(id) · \(String(describing: sliceLetter))" }

    var inspectorProperties: [ObjectProperty] {
        [
            ObjectProperty("active", active),
            ObjectProperty("agcMode", agcMode),
            ObjectProperty("agcOffLevel", agcOffLevel),
            ObjectProperty("agcThreshold", agcThreshold),
            ObjectProperty("agcThresholdMode", agcThresholdMode),
            ObjectProperty("anfAdaptMode", anfAdaptMode),
            ObjectProperty("anfDelay", anfDelay),
            ObjectProperty("anfEnabled", anfEnabled),
            ObjectProperty("anfIsdftMode", anfIsdftMode),
            ObjectProperty("anfLevel", anfLevel),
            ObjectProperty("anfWlen", anfWlen),
            ObjectProperty("anfl", anfl),
            ObjectProperty("anflDelay", anflDelay),
            ObjectProperty("anflFilterSize", anflFilterSize),
            ObjectProperty("anflLeakageLevel", anflLeakageLevel),
            ObjectProperty("anflLevel", anflLevel),
            ObjectProperty("anft", anft),
            ObjectProperty("anftMinDb", anftMinDb),
            ObjectProperty("anftToneDbDiff", anftToneDbDiff),
            ObjectProperty("apfEnabled", apfEnabled),
            ObjectProperty("apfLevel", apfLevel),
            ObjectProperty("audioGain", audioGain),
            ObjectProperty("audioMute", audioMute),
            ObjectProperty("audioPan", audioPan),
            ObjectProperty("autoPan", autoPan),
            ObjectProperty("chainMode", chainMode),
            ObjectProperty("clientHandle", clientHandle.hex),
            ObjectProperty("daxChannel", daxChannel),
            ObjectProperty("daxChoices", daxChoices),
            ObjectProperty("daxClients", daxClients),
            ObjectProperty("daxIqChannel", daxIqChannel),
            ObjectProperty("daxTxEnabled", daxTxEnabled),
            ObjectProperty("detached", detached),
            ObjectProperty("dfmPreDeEmphasisEnabled", dfmPreDeEmphasisEnabled),
            ObjectProperty("digitalLowerOffset", digitalLowerOffset),
            ObjectProperty("digitalUpperOffset", digitalUpperOffset),
            ObjectProperty("diversityChild", diversityChild),
            ObjectProperty("diversityEnabled", diversityEnabled),
            ObjectProperty("diversityIndex", diversityIndex),
            ObjectProperty("diversityParent", diversityParent),
            ObjectProperty("esc", esc),
            ObjectProperty("escGain", escGain),
            ObjectProperty("escPhaseShift", escPhaseShift),
            ObjectProperty("filterHigh", filterHigh),
            ObjectProperty("filterLow", filterLow),
            ObjectProperty("filters", filters),
            ObjectProperty("fmDeviation", fmDeviation),
            ObjectProperty("fmRepeaterOffset", fmRepeaterOffset),
            ObjectProperty("fmToneBurstEnabled", fmToneBurstEnabled),
            ObjectProperty("fmToneFreq", fmToneFreq),
            ObjectProperty("fmToneMode", fmToneMode),
            ObjectProperty("frequency", frequency),
            ObjectProperty("id", id),
            ObjectProperty("inUse", inUse),
            ObjectProperty("locked", locked),
            ObjectProperty("loopAEnabled", loopAEnabled),
            ObjectProperty("loopBEnabled", loopBEnabled),
            ObjectProperty("maxInternalPaPower", maxInternalPaPower),
            ObjectProperty("mode", mode),
            ObjectProperty("modeList", modeList),
            ObjectProperty("nbEnabled", nbEnabled),
            ObjectProperty("nbLevel", nbLevel),
            ObjectProperty("nr2", nr2),
            ObjectProperty("nrAdaptMode", nrAdaptMode),
            ObjectProperty("nrDelay", nrDelay),
            ObjectProperty("nrEnabled", nrEnabled),
            ObjectProperty("nrIsdftMode", nrIsdftMode),
            ObjectProperty("nrLevel", nrLevel),
            ObjectProperty("nrWlen", nrWlen),
            ObjectProperty("nrf", nrf),
            ObjectProperty("nrfWinc", nrfWinc),
            ObjectProperty("nrfWlen", nrfWlen),
            ObjectProperty("nrl", nrl),
            ObjectProperty("nrlDelay", nrlDelay),
            ObjectProperty("nrlFilterSize", nrlFilterSize),
            ObjectProperty("nrlLeakageLevel", nrlLeakageLevel),
            ObjectProperty("nrlLevel", nrlLevel),
            ObjectProperty("owner", owner),
            ObjectProperty("panadapterId", panadapterId.hex),
            ObjectProperty("playbackEnabled", playbackEnabled),
            ObjectProperty("postDemodBypassEnabled", postDemodBypassEnabled),
            ObjectProperty("postDemodHigh", postDemodHigh),
            ObjectProperty("postDemodLow", postDemodLow),
            ObjectProperty("qskEnabled", qskEnabled),
            ObjectProperty("recordEnabled", recordEnabled),
            ObjectProperty("recordLength", recordLength),
            ObjectProperty("repeaterOffsetDirection", repeaterOffsetDirection),
            ObjectProperty("rfGain", rfGain),
            ObjectProperty("ritEnabled", ritEnabled),
            ObjectProperty("ritOffset", ritOffset),
            ObjectProperty("rttyMark", rttyMark),
            ObjectProperty("rttyShift", rttyShift),
            ObjectProperty("rxAnt", rxAnt),
            ObjectProperty("rxAntList", rxAntList),
            ObjectProperty("rxErrormHz", rxErrormHz),
            ObjectProperty("sampleRate", sampleRate),
            ObjectProperty("sliceLetter", sliceLetter),
            ObjectProperty("splitId", splitId),
            ObjectProperty("squelchAvgFactor", squelchAvgFactor),
            ObjectProperty("squelchEnabled", squelchEnabled),
            ObjectProperty("squelchHangDelay", squelchHangDelay),
            ObjectProperty("squelchLevel", squelchLevel),
            ObjectProperty("squelchTriggeredWeight", squelchTriggeredWeight),
            ObjectProperty("step", step),
            ObjectProperty("stepList", stepList),
            ObjectProperty("txAnt", txAnt),
            ObjectProperty("txAntList", txAntList),
            ObjectProperty("txEnabled", txEnabled),
            ObjectProperty("txOffsetFreq", txOffsetFreq),
            ObjectProperty("wide", wide),
            ObjectProperty("wnbEnabled", wnbEnabled),
            ObjectProperty("wnbLevel", wnbLevel),
            ObjectProperty("xitEnabled", xitEnabled),
            ObjectProperty("xitOffset", xitOffset),
        ]
    }
}

extension Meter: InspectableObject {
    var inspectorID: String { String(describing: id) }
    var inspectorTitle: String { "Meter \(id) · \(name)" }

    var inspectorProperties: [ObjectProperty] {
        [
            ObjectProperty("desc", desc),
            ObjectProperty("fps", fps),
            ObjectProperty("group", group),
            ObjectProperty("high", high),
            ObjectProperty("id", id),
            ObjectProperty("low", low),
            ObjectProperty("name", name),
            ObjectProperty("peak", peak),
            ObjectProperty("source", source),
            ObjectProperty("units", units),
            ObjectProperty("value", value),
        ]
    }
}

extension Amplifier: InspectableObject {
    var inspectorID: String { String(describing: id) }
    var inspectorTitle: String { "Amplifier \(id.hex)" }

    var inspectorProperties: [ObjectProperty] {
        [
            ObjectProperty("ant", ant),
            ObjectProperty("antennaDict", antennaDict),
            ObjectProperty("handle", handle.hex),
            ObjectProperty("id", id.hex),
            ObjectProperty("ip", ip),
            ObjectProperty("model", model),
            ObjectProperty("port", port),
            ObjectProperty("serialNumber", serialNumber),
            ObjectProperty("state", state),
        ]
    }
}

extension Atu: InspectableObject {
    var inspectorTitle: String { "ATU" }

    var inspectorProperties: [ObjectProperty] {
        [
            ObjectProperty("enabled", enabled),
            ObjectProperty("memoriesEnabled", memoriesEnabled),
            ObjectProperty("status", status),
            ObjectProperty("usingMemory", usingMemory),
        ]
    }
}

extension BandSetting: InspectableObject {
    var inspectorID: String { String(describing: id) }
    var inspectorTitle: String { "Band \(name) (\(id))" }

    var inspectorProperties: [ObjectProperty] {
        [
            ObjectProperty("accTxEnabled", accTxEnabled),
            ObjectProperty("accTxReqEnabled", accTxReqEnabled),
            ObjectProperty("hwAlcEnabled", hwAlcEnabled),
            ObjectProperty("id", id),
            ObjectProperty("inhibit", inhibit),
            ObjectProperty("name", name),
            ObjectProperty("rcaTxReqEnabled", rcaTxReqEnabled),
            ObjectProperty("rfPower", rfPower),
            ObjectProperty("tunePower", tunePower),
            ObjectProperty("tuneTxSuppress", tuneTxSuppress),
            ObjectProperty("tx1Enabled", tx1Enabled),
            ObjectProperty("tx2Enabled", tx2Enabled),
            ObjectProperty("tx3Enabled", tx3Enabled),
        ]
    }
}

extension Cwx: InspectableObject {
    var inspectorTitle: String { "CWX" }

    var inspectorProperties: [ObjectProperty] {
        [
            ObjectProperty("breakInDelay", breakInDelay),
            ObjectProperty("daxSidetoneEnabled", daxSidetoneEnabled),
            ObjectProperty("mfSidetoneEnabled", mfSidetoneEnabled),
            ObjectProperty("qskEnabled", qskEnabled),
            ObjectProperty("wpm", wpm),
        ]
    }
}

extension Equalizer: InspectableObject {
    var inspectorID: String { String(describing: id) }
    var inspectorTitle: String { "Equalizer \(id)" }

    var inspectorProperties: [ObjectProperty] {
        [
            ObjectProperty("eqEnabled", eqEnabled),
            ObjectProperty("hz1000", hz1000),
            ObjectProperty("hz125", hz125),
            ObjectProperty("hz2000", hz2000),
            ObjectProperty("hz250", hz250),
            ObjectProperty("hz4000", hz4000),
            ObjectProperty("hz500", hz500),
            ObjectProperty("hz63", hz63),
            ObjectProperty("hz8000", hz8000),
            ObjectProperty("id", id),
        ]
    }
}

extension Gps: InspectableObject {
    var inspectorTitle: String { "GPS" }

    var inspectorProperties: [ObjectProperty] {
        [
            ObjectProperty("altitude", altitude),
            ObjectProperty("frequencyError", frequencyError),
            ObjectProperty("grid", grid),
            ObjectProperty("installed", installed),
            ObjectProperty("latitude", latitude),
            ObjectProperty("longitude", longitude),
            ObjectProperty("speed", speed),
            ObjectProperty("time", time),
            ObjectProperty("track", track),
            ObjectProperty("tracked", tracked),
            ObjectProperty("visible", visible),
        ]
    }
}

extension Interlock: InspectableObject {
    var inspectorTitle: String { "Interlock" }

    var inspectorProperties: [ObjectProperty] {
        [
            ObjectProperty("accTxDelay", accTxDelay),
            ObjectProperty("accTxEnabled", accTxEnabled),
            ObjectProperty("accTxReqEnabled", accTxReqEnabled),
            ObjectProperty("accTxReqPolarity", accTxReqPolarity),
            ObjectProperty("amplifier", amplifier),
            ObjectProperty("rcaTxReqEnabled", rcaTxReqEnabled),
            ObjectProperty("rcaTxReqPolarity", rcaTxReqPolarity),
            ObjectProperty("reason", reason),
            ObjectProperty("source", source),
            ObjectProperty("state", state),
            ObjectProperty("timeout", timeout),
            ObjectProperty("tuneTxSuppress", tuneTxSuppress),
            ObjectProperty("tx1Delay", tx1Delay),
            ObjectProperty("tx1Enabled", tx1Enabled),
            ObjectProperty("tx2Delay", tx2Delay),
            ObjectProperty("tx2Enabled", tx2Enabled),
            ObjectProperty("tx3Delay", tx3Delay),
            ObjectProperty("tx3Enabled", tx3Enabled),
            ObjectProperty("txAllowed", txAllowed),
            ObjectProperty("txClientHandle", txClientHandle.hex),
            ObjectProperty("txDelay", txDelay),
        ]
    }
}

extension Memory: InspectableObject {
    var inspectorID: String { String(describing: id) }
    var inspectorTitle: String { "Memory \(id) · \(name)" }

    var inspectorProperties: [ObjectProperty] {
        [
            ObjectProperty("digitalLowerOffset", digitalLowerOffset),
            ObjectProperty("digitalUpperOffset", digitalUpperOffset),
            ObjectProperty("filterHigh", filterHigh),
            ObjectProperty("filterLow", filterLow),
            ObjectProperty("frequency", frequency),
            ObjectProperty("group", group),
            ObjectProperty("id", id),
            ObjectProperty("mode", mode),
            ObjectProperty("name", name),
            ObjectProperty("offset", offset),
            ObjectProperty("offsetDirection", offsetDirection),
            ObjectProperty("owner", owner),
            ObjectProperty("rfPower", rfPower),
            ObjectProperty("rttyMark", rttyMark),
            ObjectProperty("rttyShift", rttyShift),
            ObjectProperty("squelchEnabled", squelchEnabled),
            ObjectProperty("squelchLevel", squelchLevel),
            ObjectProperty("step", step),
            ObjectProperty("toneMode", toneMode),
            ObjectProperty("toneValue", toneValue),
        ]
    }
}

extension Profile: InspectableObject {
    var inspectorID: String { String(describing: id) }
    var inspectorTitle: String { "Profile \(id)" }

    var inspectorProperties: [ObjectProperty] {
        [
            ObjectProperty("current", current),
            ObjectProperty("id", id),
            ObjectProperty("list", list),
        ]
    }
}

extension Tnf: InspectableObject {
    var inspectorID: String { String(describing: id) }
    var inspectorTitle: String { "TNF \(id)" }

    var inspectorProperties: [ObjectProperty] {
        [
            ObjectProperty("depth", depth),
            ObjectProperty("frequency", frequency),
            ObjectProperty("id", id),
            ObjectProperty("permanent", permanent),
            ObjectProperty("width", width),
        ]
    }
}

extension Transmit: InspectableObject {
    var inspectorTitle: String { "Transmit" }

    var inspectorProperties: [ObjectProperty] {
        [
            ObjectProperty("carrierLevel", carrierLevel),
            ObjectProperty("companderEnabled", companderEnabled),
            ObjectProperty("companderLevel", companderLevel),
            ObjectProperty("cwBreakInDelay", cwBreakInDelay),
            ObjectProperty("cwBreakInEnabled", cwBreakInEnabled),
            ObjectProperty("cwIambicEnabled", cwIambicEnabled),
            ObjectProperty("cwIambicMode", cwIambicMode),
            ObjectProperty("cwIambicModeWert", cwIambicModeWert),
            ObjectProperty("cwMonitorGain", cwMonitorGain),
            ObjectProperty("cwMonitorPan", cwMonitorPan),
            ObjectProperty("cwPitch", cwPitch),
            ObjectProperty("cwSidetoneEnabled", cwSidetoneEnabled),
            ObjectProperty("cwSpeed", cwSpeed),
            ObjectProperty("cwSwapPaddles", cwSwapPaddles),
            ObjectProperty("cwSyncCwxEnabled", cwSyncCwxEnabled),
            ObjectProperty("cwlEnabled", cwlEnabled),
            ObjectProperty("daxEnabled", daxEnabled),
            ObjectProperty("frequency", frequency),
            ObjectProperty("hwAlcEnabled", hwAlcEnabled),
            ObjectProperty("inhibit", inhibit),
            ObjectProperty("maxInternalPaPower", maxInternalPaPower),
            ObjectProperty("maxPowerLevel", maxPowerLevel),
            ObjectProperty("meterInRxEnabled", meterInRxEnabled),
            ObjectProperty("micAccEnabled", micAccEnabled),
            ObjectProperty("micBiasEnabled", micBiasEnabled),
            ObjectProperty("micBoostEnabled", micBoostEnabled),
            ObjectProperty("micLevel", micLevel),
            ObjectProperty("micSelection", micSelection),
            ObjectProperty("mox", mox),
            ObjectProperty("pttMicOverride", pttMicOverride),
            ObjectProperty("rawIqEnabled", rawIqEnabled),
            ObjectProperty("rfPower", rfPower),
            ObjectProperty("speechProcessorEnabled", speechProcessorEnabled),
            ObjectProperty("speechProcessorLevel", speechProcessorLevel),
            ObjectProperty("ssbMonitorGain", ssbMonitorGain),
            ObjectProperty("ssbMonitorPan", ssbMonitorPan),
            ObjectProperty("tune", tune),
            ObjectProperty("tuneMode", tuneMode),
            ObjectProperty("tunePower", tunePower),
            ObjectProperty("txAntenna", txAntenna),
            ObjectProperty("txFilterChanges", txFilterChanges),
            ObjectProperty("txFilterHigh", txFilterHigh),
            ObjectProperty("txFilterLow", txFilterLow),
            ObjectProperty("txInWaterfallEnabled", txInWaterfallEnabled),
            ObjectProperty("txMonitorAvailable", txMonitorAvailable),
            ObjectProperty("txMonitorEnabled", txMonitorEnabled),
            ObjectProperty("txRfPowerChanges", txRfPowerChanges),
            ObjectProperty("txSliceMode", txSliceMode),
            ObjectProperty("voxDelay", voxDelay),
            ObjectProperty("voxEnabled", voxEnabled),
            ObjectProperty("voxLevel", voxLevel),
        ]
    }
}

extension Wan: InspectableObject {
    var inspectorTitle: String { "WAN" }

    var inspectorProperties: [ObjectProperty] {
        [
            ObjectProperty("publicTlsPort", publicTlsPort),
            ObjectProperty("publicUdpPort", publicUdpPort),
            ObjectProperty("publicUpnpTlsPort", publicUpnpTlsPort),
            ObjectProperty("publicUpnpUdpPort", publicUpnpUdpPort),
            ObjectProperty("radioAuthenticated", radioAuthenticated),
            ObjectProperty("serverConnected", serverConnected),
            ObjectProperty("upnpSupported", upnpSupported),
        ]
    }
}

extension Waveform: InspectableObject {
    var inspectorTitle: String { "Waveform" }

    var inspectorProperties: [ObjectProperty] {
        [
            ObjectProperty("list", list),
        ]
    }
}

extension Xvtr: InspectableObject {
    var inspectorID: String { String(describing: id) }
    var inspectorTitle: String { "XVTR \(id) · \(name)" }

    var inspectorProperties: [ObjectProperty] {
        [
            ObjectProperty("id", id),
            ObjectProperty("ifFrequency", ifFrequency),
            ObjectProperty("isValid", isValid),
            ObjectProperty("loError", loError),
            ObjectProperty("maxPower", maxPower),
            ObjectProperty("name", name),
            ObjectProperty("order", order),
            ObjectProperty("preferred", preferred),
            ObjectProperty("rfFrequency", rfFrequency),
            ObjectProperty("rxGain", rxGain),
            ObjectProperty("rxOnly", rxOnly),
            ObjectProperty("twoMeterInt", twoMeterInt),
        ]
    }
}

extension UsbCable: InspectableObject {
    var inspectorID: String { String(describing: id) }
    var inspectorTitle: String { "USB Cable \(id)" }

    var inspectorProperties: [ObjectProperty] {
        [
            ObjectProperty("autoReport", autoReport),
            ObjectProperty("band", band),
            ObjectProperty("dataBits", dataBits),
            ObjectProperty("enable", enable),
            ObjectProperty("flowControl", flowControl),
            ObjectProperty("id", id),
            ObjectProperty("name", name),
            ObjectProperty("parity", parity),
            ObjectProperty("pluggedIn", pluggedIn),
            ObjectProperty("polarity", polarity),
            ObjectProperty("preamp", preamp),
            ObjectProperty("source", source),
            ObjectProperty("sourceRxAnt", sourceRxAnt),
            ObjectProperty("sourceSlice", sourceSlice),
            ObjectProperty("sourceTxAnt", sourceTxAnt),
            ObjectProperty("speed", speed),
            ObjectProperty("stopBits", stopBits),
            ObjectProperty("usbLog", usbLog),
        ]
    }
}

extension StreamStatus: InspectableObject {
    var inspectorID: String { type.rawValue }
    var inspectorTitle: String { "Stream \(type.rawValue)" }

    var inspectorProperties: [ObjectProperty] {
        [
            ObjectProperty("errors", errors),
            ObjectProperty("packets", packets),
            ObjectProperty("type", type),
        ]
    }
}
