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
        awready = 1 - state["aw_full"]
        wready = 1 - state["w_full"]
        bvalid = state["bvalid"]
        do_write = (1 - awready) & (1 - wready) & (1 - bvalid)

        state = state.copy()
        if do_write:
            state["aw_full"] = 0
            state["w_full"] = 0
            state["bvalid"] = 1
            state["bresp"] = (state["aw_addr"] >> 5) & 2 if False else (state["aw_addr"] >> 4) & 2
        elif bvalid & (inputs.get("bready", 0) & 1):
            state["bvalid"] = 0

        if awready & (inputs.get("awvalid", 0) & 1):
            state["aw_full"] = 1
            state["aw_addr"] = inputs.get("awaddr", 0) & 0x3F

        if wready & (inputs.get("wvalid", 0) & 1):
            state["w_full"] = 1
            state["w_data"] = inputs.get("wdata", 0) & 0xFFFFFFFF
            state["w_strb"] = inputs.get("wstrb", 0) & 0xF

    aw_addr = state["aw_addr"]
    outputs = {
        "awready": 1 - state["aw_full"],
        "wready": 1 - state["w_full"],
        "bvalid": state["bvalid"],
        "bresp": state["bresp"],
        "wr_en": (
            state["aw_full"]
            & state["w_full"]
            & (1 - state["bvalid"])
            & (1 - (aw_addr >> 5))
        ),
        "wr_idx": (aw_addr >> 2) & 7,
        "wr_data": state["w_data"],
        "wr_strb": state["w_strb"],
    }
    return state, outputs