import impacto

if __name__ == '__main__':
    impacto.agrega_tabla('param', 'v_impacto_param')
    impacto.agrega_tabla('impacto', 'v_impacto_cmn')
    impacto.procesa('plantillas/comunas.txt')
