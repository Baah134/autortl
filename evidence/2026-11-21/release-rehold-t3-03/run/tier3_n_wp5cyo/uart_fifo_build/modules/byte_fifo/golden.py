DEPTH = 8


def init():
    return dict(buffer=[0] * DEPTH, read_ptr=0, write_ptr=0, occupancy=0)


def step(state, inputs):
    buffer = state["buffer"]
    read_ptr = state["read_ptr"]
    write_ptr = state["write_ptr"]
    occupancy = state["occupancy"]

    if inputs.get("rst", 0) & 1:
        read_ptr = 0
        write_ptr = 0
        occupancy = 0
    else:
        push = occupancy < DEPTH and (inputs.get("in_valid", 0) & 1)
        pop = occupancy > 0 and (inputs.get("out_ready", 0) & 1)

        if pop:
            read_ptr = (read_ptr + 1) % DEPTH
            occupancy -= 1

        if push:
            buffer[write_ptr] = inputs.get("in_data", 0) & 255
            write_ptr = (write_ptr + 1) % DEPTH
            occupancy += 1

    state["read_ptr"] = read_ptr
    state["write_ptr"] = write_ptr
    state["occupancy"] = occupancy

    out_data = 0
    if occupancy > 0:
        out_data = buffer[read_ptr]

    outputs = dict(
        in_ready=int(occupancy < DEPTH),
        out_data=out_data,
        out_valid=int(occupancy > 0),
    )
    return state, outputs