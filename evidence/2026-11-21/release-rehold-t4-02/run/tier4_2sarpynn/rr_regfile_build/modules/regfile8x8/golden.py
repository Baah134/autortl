def init():
    return {"mem": [0] * 8, "rd_data": 0}


def step(state, inputs):
    if inputs.get("rst", 0) & 1:
        state["mem"] = [0] * 8
        state["rd_data"] = 0
    else:
        mem = state["mem"]
        rd_addr = inputs.get("rd_addr", 0) & 7
        state["rd_data"] = mem[rd_addr]

        if inputs.get("wr_en", 0) & 1:
            wr_addr = inputs.get("wr_addr", 0) & 7
            mem[wr_addr] = inputs.get("wr_data", 0) & 255

    return state, {"rd_data": state["rd_data"]}