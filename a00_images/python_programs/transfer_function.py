from math import floor


def transfer_function(li, gamma):
    # Convert to linear transfer function
    output = []
    for item in li:
        output.append(floor((item / 255) ** (gamma/2.2) * 255))
    return output

values = [0, 51, 102, 153, 204, 255]
print(transfer_function(values, 2.2))
print(transfer_function(values, 2.0))
print(transfer_function(values, 1))