# Example 1 needs correction to compare after nine calls.
# Call eight samples clean before the edge that updates it.


def init():
    return {"clean": 0, "count": 0}


def step(state, inputs):
    clean = state["clean"]
    count = state["count"]
    outputs = {"clean": clean}

    rst = inputs.get("rst", 0) & 1
    noisy = inputs.get("noisy", 0) & 1

    if rst:
        clean = 0
        count = 0
    elif noisy == clean:
        count = 0
    elif count == 7:
        clean = noisy
        count = 0
    else:
        count += 1

    return {"clean": clean, "count": count}, outputs