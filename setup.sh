#!/bin/bash

# ELK Stack Setup Script
echo "Setting up ELK Stack configuration..."

# Create directory structure
mkdir -p config/elasticsearch
mkdir -p config/logstash/pipeline
mkdir -p config/kibana

# Create .env file
cat > .env << 'EOF'
# ELK Stack Version
ELK_VERSION=7.17.29

# Elasticsearch Configuration
ES_CLUSTER_NAME=elk-cluster
ES_HEAP_SIZE=512m
ES_PORT=9200
ES_TRANSPORT_PORT=9300
ES_SECURITY_ENABLED=false

# Logstash Configuration
LS_HEAP_SIZE=256m
LS_PORT=5000
LS_BEATS_PORT=5044
LS_HTTP_PORT=9600

# Kibana Configuration
KIBANA_PORT=5601
KIBANA_SERVER_NAME=kibana
KIBANA_SERVER_HOST=0.0.0.0
EOF

# Create Elasticsearch config
cat > config/elasticsearch/elasticsearch.yml << 'EOF'
cluster.name: "elk-cluster"
network.host: 0.0.0.0
http.port: 9200
discovery.type: single-node

# Disable security for local development
xpack.security.enabled: false
xpack.security.enrollment.enabled: false

# Memory settings
bootstrap.memory_lock: true

# Path settings
path.data: /usr/share/elasticsearch/data
path.logs: /usr/share/elasticsearch/logs
EOF

# Create Logstash config
cat > config/logstash/logstash.yml << 'EOF'
http.host: "0.0.0.0"
xpack.monitoring.elasticsearch.hosts: [ "http://elasticsearch:9200" ]
path.config: /usr/share/logstash/pipeline
EOF

# Create Logstash pipeline
cat > config/logstash/pipeline/logstash.conf << 'EOF'
input {
  beats {
    port => 5044
  }

  tcp {
    port => 5000
  }

  udp {
    port => 5000
  }
}

filter {
  # Add your filters here
  # Example: parse JSON
  if [message] =~ /^\{.*\}$/ {
    json {
      source => "message"
    }
  }
}

output {
  elasticsearch {
    hosts => ["elasticsearch:9200"]
    index => "logstash-%{+YYYY.MM.dd}"
  }

  # For debugging - remove in production
  stdout {
    codec => rubydebug
  }
}
EOF

# Create Kibana config
cat > config/kibana/kibana.yml << 'EOF'
server.name: kibana
server.host: 0.0.0.0
server.port: 5601

elasticsearch.hosts: ["http://elasticsearch:9200"]
elasticsearch.username: ""
elasticsearch.password: ""

# Disable security for local development
xpack.security.enabled: false
xpack.encryptedSavedObjects.encryptionKey: "something_at_least_32_characters_long"

# Logging
logging.appenders.file.type: file
logging.appenders.file.fileName: /usr/share/kibana/logs/kibana.log
logging.appenders.file.layout.type: json
logging.root.level: info
EOF

echo "Configuration files created successfully!"
echo ""
echo "Directory structure:"
echo "├── docker-compose.yml"
echo "├── .env"
echo "├── setup.sh"
echo "└── config/"
echo "    ├── elasticsearch/"
echo "    │   └── elasticsearch.yml"
echo "    ├── logstash/"
echo "    │   ├── logstash.yml"
echo "    │   └── pipeline/"
echo "    │       └── logstash.conf"
echo "    └── kibana/"
echo "        └── kibana.yml"
echo ""
echo "Now run: docker-compose up -d"
EOF
