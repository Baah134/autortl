def init():
    table = []
    for byte in range(256):
        crc = byte << 8
        for bit in range(8):
            if crc & 0x8000:
                crc = ((crc << 1) ^ 0x1021) & 0xFFFF
            else:
                crc = (crc << 1) & 0xFFFF
        table.append(crc)
    return dict(frame_crc=0xFFFF, table=table)


def step(state, inputs):
    if inputs.get("rst", 0) & 1:
        state["frame_crc"] = 0xFFFF
        return state, dict(out_crc=0, out_last=0)

    data = inputs.get("in_data", 0) & 0xFF
    last = inputs.get("in_last", 0) & 1
    frame_crc = state["frame_crc"]
    index = (frame_crc >> 8) ^ data
    crc = ((frame_crc << 8) & 0xFFFF) ^ state["table"][index]

    if last:
        state["frame_crc"] = 0xFFFF
    else:
        state["frame_crc"] = crc

    return state, dict(out_crc=crc, out_last=last)