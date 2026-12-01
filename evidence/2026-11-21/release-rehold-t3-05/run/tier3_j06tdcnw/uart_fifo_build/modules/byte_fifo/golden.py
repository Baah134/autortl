DEPTH = 8


def init():
    return dict(
        storage=[0] * DEPTH,
        read_pointer=0,
        write_pointer=0,
        occupancy=0,
    )


def step(state, inputs):
    storage = state["storage"]
    read_pointer = state["read_pointer"]
    write_pointer = state["write_pointer"]
    occupancy = state["occupancy"]

    if inputs.get("rst", 0) & 1:
        read_pointer = 0
        write_pointer = 0
        occupancy = 0
    else:
        enqueue = occupancy < DEPTH and (inputs.get("in_valid", 0) & 1)
        dequeue = occupancy > 0 and (inputs.get("out_ready", 0) & 1)

        if enqueue:
            storage[write_pointer] = inputs.get("in_data", 0) & 255
            write_pointer = (write_pointer + 1) % DEPTH
            occupancy += 1

        if dequeue:
            read_pointer = (read_pointer + 1) % DEPTH
            occupancy -= 1

    state["read_pointer"] = read_pointer
    state["write_pointer"] = write_pointer
    state["occupancy"] = occupancy

    out_data = 0
    if occupancy > 0:
        out_data = storage[read_pointer]

    outputs = dict(
        in_ready=int(occupancy < DEPTH),
        out_data=out_data,
        out_valid=int(occupancy > 0),
    )
    return state, outputs