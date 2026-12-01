def init():
    return {
        "store": [0] * 8,
        "read_pointer": 0,
        "write_pointer": 0,
    }


def step(state, inputs):
    store = state["store"]
    read_pointer = state["read_pointer"]
    write_pointer = state["write_pointer"]

    if inputs.get("rst", 0) & 1:
        read_pointer = 0
        write_pointer = 0
    else:
        occupancy = (write_pointer - read_pointer) & 15
        if occupancy < 8 and (inputs.get("in_valid", 0) & 1):
            store[write_pointer & 7] = inputs.get("in_data", 0) & 255
            write_pointer = (write_pointer + 1) & 15
        if occupancy != 0 and (inputs.get("out_ready", 0) & 1):
            read_pointer = (read_pointer + 1) & 15

    state["read_pointer"] = read_pointer
    state["write_pointer"] = write_pointer

    occupancy = (write_pointer - read_pointer) & 15
    out_data = 0
    if occupancy != 0:
        out_data = store[read_pointer & 7]

    outputs = {
        "in_ready": int(occupancy < 8),
        "out_data": out_data,
        "out_valid": int(occupancy != 0),
    }
    return state, outputs