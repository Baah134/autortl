def init():
    return {
        "aw_full": 0,
        "aw_addr": 0,
        "w_full": 0,
        "w_data": 0,
        "w_strb": 0,
        "bvalid": 0,
        "bresp": 0,
    }


def step(state, inputs):
    if inputs.get("rst", 0) & 1:
        state = init()
    else:
        aw_full = state["aw_full"]
        w_full = state["w_full"]
        bvalid = state["bvalid"]

        if aw_full and w_full and not bvalid:
            state["aw_full"] = 0
            state["w_full"] = 0
            state["bvalid"] = 1
            state["bresp"] = (state["aw_addr"] >> 5) << 1
        elif bvalid and (inputs.get("bready", 0) & 1):
            state["bvalid"] = 0

        if not aw_full and (inputs.get("awvalid", 0) & 1):
            state["aw_full"] = 1
            state["aw_addr"] = inputs.get("awaddr", 0) & 0x3F

        if not w_full and (inputs.get("wvalid", 0) & 1):
            state["w_full"] = 1
            state["w_data"] = inputs.get("wdata", 0) & 0xFFFFFFFF
            state["w_strb"] = inputs.get("wstrb", 0) & 0xF

    aw_addr = state["aw_addr"]
    wr_en = int(
        state["aw_full"]
        and state["w_full"]
        and not state["bvalid"]
        and not (aw_addr & 0x20)
    )
    outputs = {
        "awready": 1 - state["aw_full"],
        "wready": 1 - state["w_full"],
        "bvalid": state["bvalid"],
        "bresp": state["bresp"],
        "wr_en": wr_en,
        "wr_idx": (aw_addr >> 2) & 0x7,
        "wr_data": state["w_data"],
        "wr_strb": state["w_strb"],
    }
    return state, outputs