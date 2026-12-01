ADDR_BITS = 2

def init():
    return dict(queue=[], depth=1 << ADDR_BITS, overflow=0)

def step(state, inputs):
    queue = state["queue"]
    overflow = 0

    if int(inputs.get("rst", 0)) & 1:
        queue = []
        state["queue"] = queue
    else:
        if (int(inputs.get("out_ready", 0)) & 1) and queue:
            queue.pop(0)

        if int(inputs.get("wr_en", 0)) & 1:
            if len(queue) < state["depth"]:
                queue.append(int(inputs.get("wr_data", 0)) & 255)
            else:
                overflow = 1

    state["overflow"] = overflow
    out_valid = int(bool(queue))
    out_data = 0
    if out_valid:
        out_data = queue[0]

    outputs = dict(out_data=out_data, out_valid=out_valid, overflow=overflow)
    return state, outputs