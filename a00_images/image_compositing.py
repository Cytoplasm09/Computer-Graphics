def image_conmposite(A, B):
    output = []
    for i in range(3):
        output.append([A[i] + (1 - A[3]) * B[i], A[3] + (1 - A[3]) * B[3]])
    return output

print("a. ", end="")
print(image_conmposite([1.0, 1.0, 1.0, 1.0], [0.5, 0.5, 0.5, 0.5]))
print("b. ", end="")
print(image_conmposite([0.5, 0.5, 0.5, 0.5], [0.5, 0.5, 0.5, 0.5]))
print("c. ", end="")
print(image_conmposite([0.0, 0.0, 0.0, 0.0], [0.5, 0.5, 0.5, 0.5]))
print("d. ", end="")
print(image_conmposite([0.0, 0.0, 0.0, 0.0], [0.5, 0.5, 0.5, 0.0]))