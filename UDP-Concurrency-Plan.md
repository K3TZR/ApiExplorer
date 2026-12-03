# Plan: Fix UDP concurrency under Swift 6

## Current problem

`Udp.udpSocket(_:didReceive:fromAddress:withFilterContext:)` decodes a `Vita` packet on the socket delegate queue, then starts a task that captures the mutable `Udp` instance to read `_delegate`. Swift 6 rejects that transfer because `Udp` is not isolated or Sendable. `Vita` is already Sendable, but `StreamProcessor` has no isolation contract. Its current implementation, `StreamModel`, has mutable state accessed by packet processing and the UI, including `meterStream`, `rxAudioOutput`, and published statistics. Capturing the delegate alone does not establish that those accesses are safe.

The local ApiPackage is a separate dependency outside the ApiExplorer workspace. Its source must be updated there; this plan does not implement the changes.

## Proposed implementation

1. Establish ownership and lifecycle. Trace every read and write of `Udp` state and every `StreamModel` caller, including setup, bind, unbind, reconnect, audio output changes, and delegate replacement. Document which operations must remain synchronous and whether packets already queued at disconnect may be delivered. Check the existing `ApiModel` and audio isolation contracts before choosing exact annotations.
2. Isolate the UI-facing `StreamModel` and its mutable properties on `MainActor` as the initial design. Give `StreamProcessor` a matching main-actor contract and update callers explicitly. Keep socket callbacks and VITA decoding off the main actor. Review meter processing and audio forwarding for work that should instead live in a dedicated serial processor; avoid moving expensive audio decoding onto the main actor. If that work is too costly, use a dedicated stream actor and send only UI updates to `MainActor`, rather than weakening isolation.
3. Give UDP delegate registration and access a single synchronization domain. Prefer configuring an immutable, Sendable packet-delivery closure before receiving begins, or protect replacement and reads with a lock or a dedicated actor. The closure should capture only an actor-isolated processor or another safely transferable handle, not the mutable `Udp` object. Preserve safe setup and shutdown, including preventing a retain cycle and defining behavior for in-flight packets.
4. Forward decoded Sendable `Vita` values through the delivery boundary. Use a serial consumer if packet ordering is required: independent tasks can run or resume out of order. Define bounded buffering and an explicit drop policy if the consumer can fall behind, so a burst cannot create an unbounded task backlog. Check ordering and latency requirements for meter, DAX audio, and Opus separately before selecting buffer sizes or splitting paths.
5. Address compiler diagnostics at the actual isolation boundaries. Do not use `@unchecked Sendable`, `nonisolated(unsafe)`, or suppressions merely to silence the diagnostic. If an audited synchronization primitive requires an unchecked conformance, document and test its invariant. Keep unrelated protocol and API changes to the minimum required by the chosen design.

## Verification

- Build the app and build for testing with Swift 6 checks enabled; resolve diagnostics caused by the change and distinguish unrelated dependency errors.
- Add focused Swift Testing coverage for delivery, invalid packets, packet ordering or the selected drop policy, delegate lifecycle, and disconnect/reconnect with packets in flight. Test concurrent registration or shutdown if supported by the design.
- Exercise real or representative meter, DAX, and Opus traffic, checking delivery, audio continuity, disconnect behavior, and responsiveness under sustained load. Measure queue growth and latency before and after the change; use Thread Sanitizer where supported to investigate races.
- Confirm existing app consumers compile and UI-facing state is updated on its owning actor. Record any public API or behavior changes and any hardware-dependent checks that could not be performed.
