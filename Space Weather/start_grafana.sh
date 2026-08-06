jaygurubalan@Jays-MacBook-Air app % docker run -d \
  --name grafana \
  -p 3000:3000 \
  -v "$(pwd):/data" \
  grafana/grafana-oss
Unable to find image 'grafana/grafana-oss:latest' locally