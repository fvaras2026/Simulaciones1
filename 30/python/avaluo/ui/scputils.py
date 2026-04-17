import paramiko
from scp import SCPClient
from bd import bd_connection

def filecopy(origen, destino):
    client = paramiko.SSHClient()
    client.load_system_host_keys()
    client.set_missing_host_key_policy(paramiko.AutoAddPolicy())
    client.connect(bd_connection.host, 
                   port=bd_connection.ssh_port, 
                   username=bd_connection.os_user, 
                   password=bd_connection.os_password)
    with SCPClient(client.get_transport()) as scp:
        scp.put(origen, destino)
    client.close()

'''
def create_ssh_client(host, port, username, password):
    """Create and return an SSH client."""
    client = paramiko.SSHClient()
    client.load_system_host_keys()
    client.set_missing_host_key_policy(paramiko.AutoAddPolicy())
    client.connect(host, port=port, username=username, password=password)
    return client

ssh = create_ssh_client("10.30.230.37", 22, "mysql", "Mysql2025.")
with SCPClient(ssh.get_transport()) as scp:
    # Upload file
    scp.put("scputils.py", "/home/mysql/scputils.py")
ssh.close()
print("File transfer completed successfully.")
'''
