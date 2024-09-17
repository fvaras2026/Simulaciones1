import sys

alias = ['PNB_COMUNA_CNP', 'PEAC_PREN_COMUNA_CNP', 'COMUNA_ACTUAL']
with open(sys.argv[1]) as f:
    titulo = f.readline()
    l = titulo.split('|')
    pos = None
    for a in alias:
        if a in l:
            pos = l.index(a)
            break
    else:
        exit()

    print(titulo, end='')
  
    for line in f:
        l = line.split('|')
        if l[pos] in ('1101', '01101', '14201'):
            print(line, end='')
