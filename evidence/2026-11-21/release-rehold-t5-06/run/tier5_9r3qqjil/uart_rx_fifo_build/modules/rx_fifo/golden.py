ADDR_BITS = 2

def init():
    return {"queue": [], "overflow": 0, "depth": 1 << ADDR_BITS}

def step(state, inputs):
    queue = state["queue"]
    overflow = 0

    if int(inputs.get("rst", 0)) & 1:
        queue = []
    else:
        if (int(inputs.get("out_ready", 0)) & 1) and len(queue) != 0:
            queue.pop(0)

        if int(inputs.get("wr_en", 0)) & 1:
            if len(queue) < state["depth"]:
                queue.append(int(inputs.get("wr_data", 0)) & 255)
            else:
                overflow = 1

    state["queue"] = queue
    state["overflow"] = overflow

    out_valid = int(len(queue) != 0)
    out_data = 0
    if out_valid:
        out_data = queue[0]

    outputs = {"out_data": out_data, "out_valid": out_valid, "overflow": overflow}
    return state, outputs