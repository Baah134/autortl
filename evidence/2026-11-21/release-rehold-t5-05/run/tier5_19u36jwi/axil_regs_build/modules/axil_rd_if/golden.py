def init():
    return dict(rvalid=0, rdata=0, rresp=0)


def step(state, inputs):
    if inputs.get("rst", 0) & 1:
        state = init()
    elif state["rvalid"]:
        if inputs.get("rready", 0) & 1:
            state["rvalid"] = 0
    elif inputs.get("arvalid", 0) & 1:
        araddr = inputs.get("araddr", 0) & 0x3F
        state["rvalid"] = 1
        if araddr & 0x20:
            state["rdata"] = 0
            state["rresp"] = 2
        else:
            index = (araddr >> 2) & 7
            state["rdata"] = (inputs.get("regs_flat", 0) >> (32 * index)) & 0xFFFFFFFF
            state["rresp"] = 0

    outputs = dict(
        arready=1 - state["rvalid"],
        rvalid=state["rvalid"],
        rdata=state["rdata"],
        rresp=state["rresp"],
    )
    return state, outputs