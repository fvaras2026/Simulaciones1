import impacto

if __name__ == '__main__':
    impacto.agrega_tabla('param', 'v_impacto_param')
    impacto.agrega_tabla('impacto', 'v_impacto_nac')
    # impacto.agrega_tabla('impacto_aa', 'v_impacto_nac_aa')
    # impacto.agrega_tabla('impacto_ae', 'v_impacto_nac_ae')
    # impacto.agrega_tabla('impacto_ea', 'v_impacto_nac_ea')
    # impacto.agrega_tabla('impacto_ee', 'v_impacto_nac_ee')
    impacto.procesa('plantillas/pais.txt')
