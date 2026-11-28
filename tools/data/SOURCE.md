# Station data source

`uk-train-stations.csv` comes from:

- https://github.com/ellcom/UK-Train-Station-Locations

It is derived from Network Rail / ORR open data published under the Open
Government Licence v3:

- https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/

Columns used: `station_code` (CRS), `station_name`, `latitude`, `longitude`.

Refresh with:

```sh
curl -fsSL -o tools/data/uk-train-stations.csv \
  https://raw.githubusercontent.com/ellcom/UK-Train-Station-Locations/master/uk-train-stations.csv
make stations
```
