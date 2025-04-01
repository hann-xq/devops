FROM debian

COPY add_data.sh /add_data.sh
COPY data.md /data.md

RUN apt update
RUN apt install -y curl
RUN apt-get install -y jq

RUN chmod +x /add_data.sh

CMD [ "/add_data.sh", "/data.md" ]
