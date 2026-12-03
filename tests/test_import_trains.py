import csv

from import_trains import _read_train_routes, _route_key


FIELDS = [
    "",
    "TrainNumber",
    "From",
    "To",
    "StationName",
    "StationOrder",
    "ArrivalTime",
    "DepartureTime",
    "PriceFirst",
    "PriceSecond",
    "Price_Min",
    "Price_Max",
    "BookingLink",
    "Source",
]


def _row(train, order, station, arrival, departure, first, second, minimum, maximum):
    return [
        "Train",
        train,
        "Cairo",
        "Alexandria",
        station,
        str(order),
        arrival,
        departure,
        first,
        second,
        minimum,
        maximum,
        "https://tickets.example/train",
        "https://source.example/train",
    ]


def test_parser_repairs_header_groups_routes_sorts_stops_and_selects_fares(tmp_path):
    path = tmp_path / "trains.csv"
    with path.open("w", encoding="utf-8", newline="") as stream:
        writer = csv.writer(stream)
        writer.writerow(FIELDS)
        writer.writerow(_row("187", 2, "Alexandria", "08:00", "", "", "", "150", "150"))
        writer.writerow(_row("187", 1, "Cairo", "", "06:00", "", "", "150", "150"))
        writer.writerow(_row("900", 1, "Cairo", "", "07:00", "300", "200", "90", "250"))
        writer.writerow(
            _row("900", 2, "Alexandria", "09:00", "", "300", "200", "90", "250")
        )
        writer.writerow(_row("926", 1, "Cairo", "", "10:00", "", "400", "150", "400"))
        writer.writerow(
            _row("926", 2, "Alexandria", "12:00", "", "", "400", "150", "400")
        )

    rows, routes = _read_train_routes(path)
    by_key = {_route_key(route): route for route in routes}

    assert len(rows) == 6
    assert len(routes) == 3
    assert ("187", "cairo", "alexandria") in by_key

    regular = by_key[("187", "cairo", "alexandria")]
    assert regular["fare_class"] == "Regular"
    assert regular["price_min_egp"] == 150
    assert regular["price_max_egp"] == 150
    assert regular["stops"][0]["station_name"] == "Cairo"
    assert regular["stops"][0]["arrival_time"] is None
    assert regular["stops"][0]["departure_time"] == "06:00"
    assert regular["stops"][1]["arrival_time"] == "08:00"
    assert regular["stops"][1]["departure_time"] is None

    vip = by_key[("900", "cairo", "alexandria")]
    assert vip["fare_class"] == "VIP"
    assert vip["price_first_egp"] == 300
    assert vip["price_second_egp"] == 200
    assert vip["price_min_egp"] is None
    assert vip["price_max_egp"] is None

    partial_vip = by_key[("926", "cairo", "alexandria")]
    assert partial_vip["fare_class"] == "Regular"
    assert partial_vip["price_min_egp"] == 150
    assert partial_vip["price_max_egp"] == 400
