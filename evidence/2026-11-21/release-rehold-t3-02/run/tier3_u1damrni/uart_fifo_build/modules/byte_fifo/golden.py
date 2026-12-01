DEPTH = 8


def init():
    return dict(storage=[0] * DEPTH, read_ptr=0, write_ptr=0, count=0)


def step(state, inputs):
    storage = state["storage"]
    read_ptr = state["read_ptr"]
    write_ptr = state["write_ptr"]
    count = state["count"]

    if inputs.get("rst", 0) & 1:
        read_ptr = 0
        write_ptr = 0
        count = 0
    else:
        enqueue = count < DEPTH and (inputs.get("in_valid", 0) & 1)
        dequeue = count > 0 and (inputs.get("out_ready", 0) & 1)

        if enqueue:
            storage[write_ptr] = inputs.get("in_data", 0) & 255
            write_ptr = (write_ptr + 1) % DEPTH
            count += 1
        if dequeue:
            read_ptr = (read_ptr + 1) % DEPTH
            count -= 1

    state["read_ptr"] = read_ptr
    state["write_ptr"] = write_ptr
    state["count"] = count

    out_data = 0
    if count > 0:
        out_data = storage[read_ptr]

    outputs = dict(
        in_ready=int(count < DEPTH),
        out_data=out_data,
        out_valid=int(count > 0),
    )
    return state, outputs