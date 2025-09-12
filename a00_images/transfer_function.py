def transfer_function(li, gamma=2.2):
    output = []
    for item in li:
        output.append((item * 255) ** gamma / 255)
    return output

values = [0, 51, 102, 153, 204, 255]
transfer_function(values, 2.2)