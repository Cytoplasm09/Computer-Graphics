def image_conmposite(A, B):
    output = []
    for i in range(3):
        alphaA= A[3]
        alphaB= B[3]
        cA_prime= A[i]*alphaA
        cB_prime= B[i]*alphaB
        output.append(cA_prime + (1 - alphaA) * cB_prime)
    # compute alpha
    output.append(alphaA + (1 - alphaA) * alphaB)
    return output

print("a. ", end="")
print(image_conmposite([1.0, 1.0, 1.0, 1.0], [0.5, 0.5, 0.5, 0.5]))
print("b. ", end="")
print(image_conmposite([0.5, 0.5, 0.5, 0.5], [0.5, 0.5, 0.5, 0.5]))
print("c. ", end="")
print(image_conmposite([0.0, 0.0, 0.0, 0.0], [0.5, 0.5, 0.5, 0.5]))
print("d. ", end="")
print(image_conmposite([0.0, 0.0, 0.0, 0.0], [0.5, 0.5, 0.5, 0.0]))


print("3. a. ", end="")
print(image_conmposite([1.0, 0.0, 0.0, 0.5], [0.0, 0.0, 1.0, 0.5]))