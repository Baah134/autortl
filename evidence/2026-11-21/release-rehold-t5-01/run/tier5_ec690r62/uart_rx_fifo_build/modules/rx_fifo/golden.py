ADDR_BITS = 2


def init():
    return {"queue": [], "overflow": 0}


def step(state, inputs):
    if inputs.get("rst", 0) & 1:
        state = init()
    else:
        queue = state["queue"]
        count = len(queue)
        pop = (inputs.get("out_ready", 0) & 1) and count != 0
        write = inputs.get("wr_en", 0) & 1
        push = write and (count < (1 << ADDR_BITS) or pop)

        if pop:
            queue.pop(0)
        if push:
            queue.append(inputs.get("wr_data", 0) & 255)

        state["overflow"] = int(write and not push)

    queue = state["queue"]
    out_valid = int(len(queue) != 0)
    out_data = 0
    if out_valid:
        out_data = queue[0]

    outputs = {
        "out_data": out_data,
        "out_valid": out_valid,
        "overflow": state["overflow"],
    }
    return state, outputs