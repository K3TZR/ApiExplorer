import ApiPackage
import Testing

@MainActor
struct IssuePropertyTests {
    @Test func parsesReportedStatusProperties() {
        let slice = Slice(0)
        slice.parse([
            ("agc_threshold_mode", "manual"), ("anft_min_db", "-110"),
            ("anft_tone_db_diff", "12"), ("chain_mode", "CW"),
            ("max_internal_pa_power", "100")
        ])
        #expect(slice.agcThresholdMode == "manual")
        #expect(slice.anftMinDb == -110)
        #expect(slice.anftToneDbDiff == 12)
        #expect(slice.chainMode == "CW")
        #expect(slice.maxInternalPaPower == 100)

        let radio = Radio(Packet(.local, []), [], nil)
        radio.parse([
            ("cw_decode_available", "1"), ("debug_fake_pa_overtemp", "1"),
            ("debug_fake_pa_swr_fault", "0"), ("dns", "192.0.2.1"), ("iaru_region", "2")
        ])
        #expect(radio.cwDecodeAvailable)
        #expect(radio.debugFakePaOvertemp)
        #expect(!radio.debugFakePaSwrFault)
        #expect(radio.dns == "192.0.2.1")
        #expect(radio.iaruRegion == 2)

        let panadapter = Panadapter(1)
        panadapter.parse([("noise_floor_range", "1.5")])
        #expect(panadapter.noiseFloorRange == 1.5)

        let transmit = Transmit()
        transmit.parse([("ptt_mic_override", "1"), ("max_internal_pa_power", "100")])
        #expect(transmit.pttMicOverride)
        #expect(transmit.maxInternalPaPower == 100)

        let interlock = Interlock()
        interlock.parse([("tune_tx_suppress", "1")])
        #expect(interlock.tuneTxSuppress)
    }
}
