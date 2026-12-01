def init():
    return dict()


def step(state, inputs):
    mask = 255
    if inputs.get("rst", 0) & 1:
        return init(), dict(quotient=0, remainder=0)

    dividend = inputs.get("dividend", 0) & mask
    divisor = inputs.get("divisor", 0) & mask

    if divisor == 0:
        quotient = mask
        remainder = dividend
    else:
        quotient = dividend // divisor
        remainder = dividend % divisor

    return state, dict(quotient=quotient & mask, remainder=remainder & mask)