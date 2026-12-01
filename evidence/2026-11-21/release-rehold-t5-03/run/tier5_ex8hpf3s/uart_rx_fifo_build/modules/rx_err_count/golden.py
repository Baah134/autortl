def init():
    return {"ferr_count": 0, "ovf_count": 0}


def step(state, inputs):
    if inputs.get("rst", 0) & 1:
        ferr_count = 0
        ovf_count = 0
    else:
        ferr_count = min(15, state["ferr_count"] + (inputs.get("ferr_in", 0) & 1))
        ovf_count = min(15, state["ovf_count"] + (inputs.get("ovf_in", 0) & 1))

    state["ferr_count"] = ferr_count
    state["ovf_count"] = ovf_count
    outputs = {"ferr_count": ferr_count, "ovf_count": ovf_count}
    return state, outputs