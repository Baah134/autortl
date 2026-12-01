def init():
    return dict(ferr_count=0, ovf_count=0)

def step(state, inputs):
    if inputs.get("rst", 0) & 1:
        next_state = init()
    else:
        ferr_count = min(15, state["ferr_count"] + (inputs.get("ferr_in", 0) & 1))
        ovf_count = min(15, state["ovf_count"] + (inputs.get("ovf_in", 0) & 1))
        next_state = dict(ferr_count=ferr_count, ovf_count=ovf_count)
    return next_state, next_state.copy()