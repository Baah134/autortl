def init():
    return dict(aw_full=0, aw_addr=0, w_full=0, w_data=0, w_strb=0,
                bvalid=0, bresp=0)


def step(state, inputs):
    if inputs.get("rst", 0) & 1:
        state = init()
    else:
        aw_full = state["aw_full"]
        w_full = state["w_full"]
        bvalid = state["bvalid"]
        do_write = aw_full & w_full & (bvalid ^ 1)

        if do_write:
            state["aw_full"] = 0
            state["w_full"] = 0
            state["bvalid"] = 1
            state["bresp"] = (state["aw_addr"] >> 4) & 2
        elif bvalid & (inputs.get("bready", 0) & 1):
            state["bvalid"] = 0

        if (aw_full ^ 1) & (inputs.get("awvalid", 0) & 1):
            state["aw_full"] = 1
            state["aw_addr"] = inputs.get("awaddr", 0) & 0x3F

        if (w_full ^ 1) & (inputs.get("wvalid", 0) & 1):
            state["w_full"] = 1
            state["w_data"] = inputs.get("wdata", 0) & 0xFFFFFFFF
            state["w_strb"] = inputs.get("wstrb", 0) & 0xF

    aw_addr = state["aw_addr"]
    aw_full = state["aw_full"]
    w_full = state["w_full"]
    bvalid = state["bvalid"]
    in_range = (aw_addr >> 5) ^ 1

    outputs = dict(
        awready=aw_full ^ 1,
        wready=w_full ^ 1,
        bvalid=bvalid,
        bresp=state["bresp"],
        wr_en=aw_full & w_full & (bvalid ^ 1) & in_range,
        wr_idx=(aw_addr >> 2) & 7,
        wr_data=state["w_data"],
        wr_strb=state["w_strb"],
    )
    return state, outputs