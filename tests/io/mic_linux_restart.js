// The case runs only in the Linux C lane.
io_eff(CID(MicTest.cases), () => 0);
io_eff(CID(MicTest.wait), () => ({ $: CID(Unit) }));
io_eff(CID(MicTest.check), () => ({ $: CID(Unit) }));
