def init():
    return {"clean": 0, "counter": 0}


def step(state, inputs):
    clean = state["clean"]
    counter = state["counter"]
    outputs = {"clean": clean}

    rst = inputs.get("rst", 0) & 1
    noisy = inputs.get("noisy", 0) & 1

    if rst:
        clean = 0
        counter = 0
    elif noisy == clean:
        counter = 0
    elif counter == 7:
        clean = noisy
        counter = 0
    else:
        counter += 1

    return {"clean": clean, "counter": counter}, outputs