DEPTH = 8


def init():
    return {"queue": []}


def step(state, inputs):
    if inputs.get("rst", 0) & 1:
        queue = []
    else:
        queue = state["queue"]
        occupancy = len(queue)
        enqueue = occupancy < DEPTH and (inputs.get("in_valid", 0) & 1)
        dequeue = occupancy > 0 and (inputs.get("out_ready", 0) & 1)

        if enqueue or dequeue:
            queue = queue.copy()
            if dequeue:
                queue.pop(0)
            if enqueue:
                queue.append(inputs.get("in_data", 0) & 255)

    occupancy = len(queue)
    out_data = 0
    if occupancy > 0:
        out_data = queue[0]

    outputs = {
        "in_ready": int(occupancy < DEPTH),
        "out_data": out_data,
        "out_valid": int(occupancy > 0),
    }
    return {"queue": queue}, outputs