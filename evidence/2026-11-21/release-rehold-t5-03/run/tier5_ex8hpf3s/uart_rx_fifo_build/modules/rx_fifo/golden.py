ADDR_BITS = 2


def init():
    return {"queue": [], "depth": 1 << ADDR_BITS, "overflow": 0}


def step(state, inputs):
    queue = state["queue"]
    overflow = 0

    if inputs.get("rst", 0) & 1:
        queue = []
    else:
        if (inputs.get("out_ready", 0) & 1) and len(queue) != 0:
            queue.pop(0)

        if inputs.get("wr_en", 0) & 1:
            if len(queue) < state["depth"]:
                queue.append(inputs.get("wr_data", 0) & 255)
            else:
                overflow = 1

    state["queue"] = queue
    state["overflow"] = overflow

    out_data = 0
    out_valid = 0
    if len(queue) != 0:
        out_data = queue[0]
        out_valid = 1

    outputs = {
        "out_data": out_data,
        "out_valid": out_valid,
        "overflow": state["overflow"],
    }
    return state, outputs