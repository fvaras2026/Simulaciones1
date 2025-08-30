def filecopy(origen, destino, replace=None, filter=None):
    with (open(origen, 'r')  as f_origen, 
          open(destino, 'w') as f_destino):
        for line in f_origen:
            if filter and not filter(line):
                continue
            if replace:
                line = replace(line)
            f_destino.write(line)

if __name__ == '__main__':
    import sys
    filecopy(sys.argv[1], 
             sys.argv[2], 
             replace=lambda l : l.replace(':', ';'),
             filter=lambda l : l if l.find('global') < 0 else None)
