import sys

def reduce(s, a, b):
    return s[:a] + s[b:]

if __name__ == '__main__':
    linea = 0
    diferencias = 0
    with open(sys.argv[1]) as f1, open(sys.argv[2]) as f2:
        while True:
            l1 = f1.readline()
            l2 = f2.readline()
            if l1 == '' and l2 == '':
                break
            linea += 1
            # -33 y -8 en lugar de -32 y -7, pq esta el \n al final
            r1 = reduce(l1, -33, -8)
            r2 = reduce(l2, -33, -8)
            if r1 != r2: 
                print(f'diferencia en linea {linea}:')
                print(r1[:-1])
                print(r2[:-1])
                diferencias += 1
                # break
    print(f'lineas: {linea}')
    print(f'diferencias: {diferencias}')
