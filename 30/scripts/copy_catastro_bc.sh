mysqldump --host=10.21.1.80 --user=root --password=sdav2020 \
  --where="id_catastro <= 22" \
  --single-transaction \
  --quick \
  --no-create-info \
  av30_catastro bien_comun \
| mysql --host=10.30.230.37 --user=lfyanez --password=lfyanez av30_catastro
