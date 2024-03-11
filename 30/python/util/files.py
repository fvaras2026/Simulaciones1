import sys

if __name__ == '__main__':
    if len(sys.argv) < 2:
        print('indique archivo a revisar')
    else:
        # list = {}
        sizes = {}
        n = 0
        f = open(sys.argv[1], 'r', encoding="utf-8")
        for line in f:
            n = n + 1
            l = len(line)
            if l in sizes.keys():
                sizes[l] = sizes[l] + 1
            else:
                sizes[l] = 1
            for c in line:
                if ord(c) > 127:
                    # list[n] = line
                    print(n, line)
                    break
        print(sizes)
