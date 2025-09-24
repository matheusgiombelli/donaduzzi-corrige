import socket

def get_local_ip():
    """Tenta obter o IP host local da máquina"""
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    try:
        s.connect(("8.8.8.8", 80))
        ip = s.getsockname()[0]
    except Exception:
        ip = "127.0.0.1"
    finally:
        s.close()
    return ip

print(f"\nServidor acessível em: http://{get_local_ip()}:8000\n")