def init():
    return dict(rvalid=0, rdata=0, rresp=0)


def step(state, inputs):
    rvalid = state["rvalid"]
    rdata = state["rdata"]
    rresp = state["rresp"]

    if inputs.get("rst", 0) & 1:
        rvalid = 0
        rdata = 0
        rresp = 0
    elif rvalid:
        if inputs.get("rready", 0) & 1:
            rvalid = 0
    elif inputs.get("arvalid", 0) & 1:
        rvalid = 1
        araddr = inputs.get("araddr", 0) & 0x3F
        if araddr & 0x20:
            rdata = 0
            rresp = 2
        else:
            index = (araddr >> 2) & 7
            regs_flat = inputs.get("regs_flat", 0)
            rdata = (regs_flat >> (32 * index)) & 0xFFFFFFFF
            rresp = 0

    state = dict(rvalid=rvalid, rdata=rdata, rresp=rresp)
    outputs = dict(arready=1 - rvalid, rvalid=rvalid, rdata=rdata, rresp=rresp)
    return state, outputs