def init():
    return {"last": 3}


def step(state, inputs):
    outputs = {"grant": 0, "wr_en": 0, "wr_addr": 0, "wr_data": 0}
    if inputs.get("rst", 0) & 1:
        return init(), outputs

    req = inputs.get("req", 0) & 15
    last = state["last"]
    if req:
        for offset in range(1, 5):
            winner = (last + offset) & 3
            grant = 1 << winner
            if req & grant:
                if winner == 0:
                    addr = inputs.get("addr0", 0)
                    data = inputs.get("data0", 0)
                elif winner == 1:
                    addr = inputs.get("addr1", 0)
                    data = inputs.get("data1", 0)
                elif winner == 2:
                    addr = inputs.get("addr2", 0)
                    data = inputs.get("data2", 0)
                else:
                    addr = inputs.get("addr3", 0)
                    data = inputs.get("data3", 0)
                outputs["grant"] = grant
                outputs["wr_en"] = 1
                outputs["wr_addr"] = addr & 7
                outputs["wr_data"] = data & 255
                return {"last": winner}, outputs

    return state, outputs