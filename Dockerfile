FROM python:3.11-slim

WORKDIR /app

COPY . /app

RUN apt-get update && \
    apt-get install -y curl gnupg && \
    curl -sL https://deb.nodesource.com/setup_20.x  | bash - && \
    apt-get install -y nodejs

RUN pip install --no-cache-dir -r requirements.txt

RUN apt-get update && \
    apt-get install -y ffmpeg tzdata && \
    ln -fs /usr/share/zoneinfo/Asia/Shanghai /etc/localtime && \
    dpkg-reconfigure -f noninteractive tzdata

# 部分直播源CDN(如快手tx-origin.pull.yximgs.com)IPv6记录优先但多数服务器无IPv6出口,
# ffmpeg不会自动回退IPv4导致录制超时(返回码146),此配置强制系统解析优先IPv4
RUN printf 'precedence ::ffff:0:0/96  100\n' >> /etc/gai.conf

CMD ["python", "main.py"]
