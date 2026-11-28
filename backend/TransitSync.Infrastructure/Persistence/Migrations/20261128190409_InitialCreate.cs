using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace TransitSync.Infrastructure.Persistence.Migrations
{
    /// <inheritdoc />
    public partial class InitialCreate : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "DatasetPublications",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false),
                    SchemaVersion = table.Column<string>(type: "nvarchar(32)", maxLength: 32, nullable: false),
                    DatasetId = table.Column<string>(type: "nvarchar(120)", maxLength: 120, nullable: false),
                    GeneratedAt = table.Column<string>(type: "nvarchar(40)", maxLength: 40, nullable: false),
                    Generator = table.Column<string>(type: "nvarchar(250)", maxLength: 250, nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_DatasetPublications", x => x.Id);
                });

            migrationBuilder.CreateTable(
                name: "Sources",
                columns: table => new
                {
                    Id = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    Name = table.Column<string>(type: "nvarchar(250)", maxLength: 250, nullable: false),
                    Publisher = table.Column<string>(type: "nvarchar(250)", maxLength: 250, nullable: false),
                    Url = table.Column<string>(type: "nvarchar(1000)", maxLength: 1000, nullable: false),
                    License = table.Column<string>(type: "nvarchar(1000)", maxLength: 1000, nullable: false),
                    Type = table.Column<string>(type: "nvarchar(32)", maxLength: 32, nullable: false),
                    RetrievedAt = table.Column<string>(type: "nvarchar(32)", maxLength: 32, nullable: false),
                    Notes = table.Column<string>(type: "nvarchar(2000)", maxLength: 2000, nullable: true),
                    RecordOrder = table.Column<int>(type: "int", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Sources", x => x.Id);
                });

            migrationBuilder.CreateTable(
                name: "FareProducts",
                columns: table => new
                {
                    Id = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    Name = table.Column<string>(type: "nvarchar(200)", maxLength: 200, nullable: false),
                    CurrencyCode = table.Column<string>(type: "nvarchar(3)", maxLength: 3, nullable: false),
                    Amount = table.Column<decimal>(type: "decimal(12,2)", precision: 12, scale: 2, nullable: false),
                    SourceId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    IsEstimated = table.Column<bool>(type: "bit", nullable: false),
                    IsSynthetic = table.Column<bool>(type: "bit", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_FareProducts", x => x.Id);
                    table.ForeignKey(
                        name: "FK_FareProducts_Sources_SourceId",
                        column: x => x.SourceId,
                        principalTable: "Sources",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "ForecastRuns",
                columns: table => new
                {
                    Id = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    ModelName = table.Column<string>(type: "nvarchar(120)", maxLength: 120, nullable: false),
                    ModelVersion = table.Column<string>(type: "nvarchar(80)", maxLength: 80, nullable: false),
                    TrainingCutoff = table.Column<DateTimeOffset>(type: "datetimeoffset", nullable: false),
                    GeneratedAt = table.Column<DateTimeOffset>(type: "datetimeoffset", nullable: false),
                    MeanAbsoluteError = table.Column<double>(type: "float(12)", precision: 12, scale: 4, nullable: true),
                    RootMeanSquaredError = table.Column<double>(type: "float(12)", precision: 12, scale: 4, nullable: true),
                    WeightedAbsolutePercentageError = table.Column<double>(type: "float(9)", precision: 9, scale: 6, nullable: true),
                    SourceId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    IsEstimated = table.Column<bool>(type: "bit", nullable: false),
                    IsSynthetic = table.Column<bool>(type: "bit", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_ForecastRuns", x => x.Id);
                    table.ForeignKey(
                        name: "FK_ForecastRuns_Sources_SourceId",
                        column: x => x.SourceId,
                        principalTable: "Sources",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "ServiceCalendars",
                columns: table => new
                {
                    Id = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    StartDate = table.Column<DateOnly>(type: "date", nullable: false),
                    EndDate = table.Column<DateOnly>(type: "date", nullable: false),
                    Monday = table.Column<bool>(type: "bit", nullable: false),
                    Tuesday = table.Column<bool>(type: "bit", nullable: false),
                    Wednesday = table.Column<bool>(type: "bit", nullable: false),
                    Thursday = table.Column<bool>(type: "bit", nullable: false),
                    Friday = table.Column<bool>(type: "bit", nullable: false),
                    Saturday = table.Column<bool>(type: "bit", nullable: false),
                    Sunday = table.Column<bool>(type: "bit", nullable: false),
                    SourceId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    IsEstimated = table.Column<bool>(type: "bit", nullable: false),
                    IsSynthetic = table.Column<bool>(type: "bit", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_ServiceCalendars", x => x.Id);
                    table.ForeignKey(
                        name: "FK_ServiceCalendars_Sources_SourceId",
                        column: x => x.SourceId,
                        principalTable: "Sources",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "Stations",
                columns: table => new
                {
                    Id = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    NameAr = table.Column<string>(type: "nvarchar(300)", maxLength: 300, nullable: false),
                    NameEn = table.Column<string>(type: "nvarchar(300)", maxLength: 300, nullable: false),
                    City = table.Column<string>(type: "nvarchar(120)", maxLength: 120, nullable: false),
                    Country = table.Column<string>(type: "nvarchar(2)", maxLength: 2, nullable: false),
                    Latitude = table.Column<double>(type: "float(10)", precision: 10, scale: 7, nullable: false),
                    Longitude = table.Column<double>(type: "float(10)", precision: 10, scale: 7, nullable: false),
                    IsLit = table.Column<bool>(type: "bit", nullable: true),
                    SourceId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    SourceRef = table.Column<string>(type: "nvarchar(500)", maxLength: 500, nullable: true),
                    IsEstimated = table.Column<bool>(type: "bit", nullable: false),
                    IsSynthetic = table.Column<bool>(type: "bit", nullable: false),
                    RecordOrder = table.Column<int>(type: "int", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Stations", x => x.Id);
                    table.ForeignKey(
                        name: "FK_Stations_Sources_SourceId",
                        column: x => x.SourceId,
                        principalTable: "Sources",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "TransitLines",
                columns: table => new
                {
                    Id = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    Code = table.Column<string>(type: "nvarchar(80)", maxLength: 80, nullable: true),
                    NameAr = table.Column<string>(type: "nvarchar(300)", maxLength: 300, nullable: false),
                    NameEn = table.Column<string>(type: "nvarchar(300)", maxLength: 300, nullable: false),
                    TransportType = table.Column<string>(type: "nvarchar(32)", maxLength: 32, nullable: false),
                    Company = table.Column<string>(type: "nvarchar(250)", maxLength: 250, nullable: false),
                    City = table.Column<string>(type: "nvarchar(120)", maxLength: 120, nullable: false),
                    Country = table.Column<string>(type: "nvarchar(2)", maxLength: 2, nullable: false),
                    SourceId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    SourceRef = table.Column<string>(type: "nvarchar(500)", maxLength: 500, nullable: true),
                    Notes = table.Column<string>(type: "nvarchar(2000)", maxLength: 2000, nullable: true),
                    IsEstimated = table.Column<bool>(type: "bit", nullable: false),
                    IsSynthetic = table.Column<bool>(type: "bit", nullable: false),
                    RecordOrder = table.Column<int>(type: "int", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_TransitLines", x => x.Id);
                    table.ForeignKey(
                        name: "FK_TransitLines_Sources_SourceId",
                        column: x => x.SourceId,
                        principalTable: "Sources",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "CalendarExceptions",
                columns: table => new
                {
                    ServiceId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    ServiceDate = table.Column<DateOnly>(type: "date", nullable: false),
                    ExceptionType = table.Column<string>(type: "nvarchar(16)", maxLength: 16, nullable: false),
                    SourceId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    IsEstimated = table.Column<bool>(type: "bit", nullable: false),
                    IsSynthetic = table.Column<bool>(type: "bit", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CalendarExceptions", x => new { x.ServiceId, x.ServiceDate });
                    table.ForeignKey(
                        name: "FK_CalendarExceptions_ServiceCalendars_ServiceId",
                        column: x => x.ServiceId,
                        principalTable: "ServiceCalendars",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_CalendarExceptions_Sources_SourceId",
                        column: x => x.SourceId,
                        principalTable: "Sources",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "StationExternalIds",
                columns: table => new
                {
                    Namespace = table.Column<string>(type: "nvarchar(80)", maxLength: 80, nullable: false),
                    ExternalId = table.Column<string>(type: "nvarchar(200)", maxLength: 200, nullable: false),
                    StationId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    SourceId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    IsEstimated = table.Column<bool>(type: "bit", nullable: false),
                    IsSynthetic = table.Column<bool>(type: "bit", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_StationExternalIds", x => new { x.Namespace, x.ExternalId });
                    table.ForeignKey(
                        name: "FK_StationExternalIds_Sources_SourceId",
                        column: x => x.SourceId,
                        principalTable: "Sources",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_StationExternalIds_Stations_StationId",
                        column: x => x.StationId,
                        principalTable: "Stations",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "StationTransportTypes",
                columns: table => new
                {
                    StationId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    Type = table.Column<string>(type: "nvarchar(32)", maxLength: 32, nullable: false),
                    SourceId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    IsEstimated = table.Column<bool>(type: "bit", nullable: false),
                    IsSynthetic = table.Column<bool>(type: "bit", nullable: false),
                    RecordOrder = table.Column<int>(type: "int", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_StationTransportTypes", x => new { x.StationId, x.Type });
                    table.ForeignKey(
                        name: "FK_StationTransportTypes_Sources_SourceId",
                        column: x => x.SourceId,
                        principalTable: "Sources",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_StationTransportTypes_Stations_StationId",
                        column: x => x.StationId,
                        principalTable: "Stations",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "Transfers",
                columns: table => new
                {
                    Id = table.Column<long>(type: "bigint", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    FromStationId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    ToStationId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    MinimumTransferSeconds = table.Column<int>(type: "int", nullable: false),
                    WalkingDistanceMeters = table.Column<double>(type: "float(9)", precision: 9, scale: 2, nullable: true),
                    SourceId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    IsEstimated = table.Column<bool>(type: "bit", nullable: false),
                    IsSynthetic = table.Column<bool>(type: "bit", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Transfers", x => x.Id);
                    table.ForeignKey(
                        name: "FK_Transfers_Sources_SourceId",
                        column: x => x.SourceId,
                        principalTable: "Sources",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_Transfers_Stations_FromStationId",
                        column: x => x.FromStationId,
                        principalTable: "Stations",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_Transfers_Stations_ToStationId",
                        column: x => x.ToStationId,
                        principalTable: "Stations",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "DemandObservations",
                columns: table => new
                {
                    Id = table.Column<long>(type: "bigint", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    LineId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    StationId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: true),
                    ObservedAt = table.Column<DateTimeOffset>(type: "datetimeoffset", nullable: false),
                    IntervalMinutes = table.Column<int>(type: "int", nullable: false),
                    Count = table.Column<int>(type: "int", nullable: false),
                    SourceId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    IsEstimated = table.Column<bool>(type: "bit", nullable: false),
                    IsSynthetic = table.Column<bool>(type: "bit", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_DemandObservations", x => x.Id);
                    table.ForeignKey(
                        name: "FK_DemandObservations_Sources_SourceId",
                        column: x => x.SourceId,
                        principalTable: "Sources",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_DemandObservations_Stations_StationId",
                        column: x => x.StationId,
                        principalTable: "Stations",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_DemandObservations_TransitLines_LineId",
                        column: x => x.LineId,
                        principalTable: "TransitLines",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "DemandPredictions",
                columns: table => new
                {
                    Id = table.Column<long>(type: "bigint", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    ForecastRunId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    LineId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    TargetStart = table.Column<DateTimeOffset>(type: "datetimeoffset", nullable: false),
                    IntervalMinutes = table.Column<int>(type: "int", nullable: false),
                    PredictedCount = table.Column<int>(type: "int", nullable: false),
                    CrowdLabel = table.Column<string>(type: "nvarchar(24)", maxLength: 24, nullable: false),
                    Confidence = table.Column<double>(type: "float(6)", precision: 6, scale: 5, nullable: true),
                    SourceId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    IsEstimated = table.Column<bool>(type: "bit", nullable: false),
                    IsSynthetic = table.Column<bool>(type: "bit", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_DemandPredictions", x => x.Id);
                    table.ForeignKey(
                        name: "FK_DemandPredictions_ForecastRuns_ForecastRunId",
                        column: x => x.ForecastRunId,
                        principalTable: "ForecastRuns",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_DemandPredictions_Sources_SourceId",
                        column: x => x.SourceId,
                        principalTable: "Sources",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_DemandPredictions_TransitLines_LineId",
                        column: x => x.LineId,
                        principalTable: "TransitLines",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "FareRules",
                columns: table => new
                {
                    Id = table.Column<long>(type: "bigint", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    FareProductId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    LineId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: true),
                    OriginZone = table.Column<string>(type: "nvarchar(100)", maxLength: 100, nullable: true),
                    DestinationZone = table.Column<string>(type: "nvarchar(100)", maxLength: 100, nullable: true),
                    SourceId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    IsEstimated = table.Column<bool>(type: "bit", nullable: false),
                    IsSynthetic = table.Column<bool>(type: "bit", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_FareRules", x => x.Id);
                    table.ForeignKey(
                        name: "FK_FareRules_FareProducts_FareProductId",
                        column: x => x.FareProductId,
                        principalTable: "FareProducts",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_FareRules_Sources_SourceId",
                        column: x => x.SourceId,
                        principalTable: "Sources",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_FareRules_TransitLines_LineId",
                        column: x => x.LineId,
                        principalTable: "TransitLines",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "LineShapePoints",
                columns: table => new
                {
                    LineId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    PointSequence = table.Column<int>(type: "int", nullable: false),
                    Latitude = table.Column<double>(type: "float(10)", precision: 10, scale: 7, nullable: false),
                    Longitude = table.Column<double>(type: "float(10)", precision: 10, scale: 7, nullable: false),
                    SourceId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    IsEstimated = table.Column<bool>(type: "bit", nullable: false),
                    IsSynthetic = table.Column<bool>(type: "bit", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_LineShapePoints", x => new { x.LineId, x.PointSequence });
                    table.ForeignKey(
                        name: "FK_LineShapePoints_Sources_SourceId",
                        column: x => x.SourceId,
                        principalTable: "Sources",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_LineShapePoints_TransitLines_LineId",
                        column: x => x.LineId,
                        principalTable: "TransitLines",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "LineStops",
                columns: table => new
                {
                    LineId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    StopSequence = table.Column<int>(type: "int", nullable: false),
                    StationId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    SourceId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    IsEstimated = table.Column<bool>(type: "bit", nullable: false),
                    IsSynthetic = table.Column<bool>(type: "bit", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_LineStops", x => new { x.LineId, x.StopSequence });
                    table.ForeignKey(
                        name: "FK_LineStops_Sources_SourceId",
                        column: x => x.SourceId,
                        principalTable: "Sources",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_LineStops_Stations_StationId",
                        column: x => x.StationId,
                        principalTable: "Stations",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_LineStops_TransitLines_LineId",
                        column: x => x.LineId,
                        principalTable: "TransitLines",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "ScheduledTrips",
                columns: table => new
                {
                    Id = table.Column<string>(type: "nvarchar(200)", maxLength: 200, nullable: false),
                    LineId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    ServiceId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    HeadSign = table.Column<string>(type: "nvarchar(250)", maxLength: 250, nullable: true),
                    Direction = table.Column<string>(type: "nvarchar(16)", maxLength: 16, nullable: true),
                    SourceId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    IsEstimated = table.Column<bool>(type: "bit", nullable: false),
                    IsSynthetic = table.Column<bool>(type: "bit", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_ScheduledTrips", x => x.Id);
                    table.ForeignKey(
                        name: "FK_ScheduledTrips_ServiceCalendars_ServiceId",
                        column: x => x.ServiceId,
                        principalTable: "ServiceCalendars",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_ScheduledTrips_Sources_SourceId",
                        column: x => x.SourceId,
                        principalTable: "Sources",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_ScheduledTrips_TransitLines_LineId",
                        column: x => x.LineId,
                        principalTable: "TransitLines",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "TransitRoutes",
                columns: table => new
                {
                    Id = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    LineId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: true),
                    FromStationId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    ToStationId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    TransportType = table.Column<string>(type: "nvarchar(32)", maxLength: 32, nullable: false),
                    Company = table.Column<string>(type: "nvarchar(250)", maxLength: 250, nullable: false),
                    Departure = table.Column<string>(type: "nvarchar(8)", maxLength: 8, nullable: false),
                    Arrival = table.Column<string>(type: "nvarchar(8)", maxLength: 8, nullable: false),
                    HeadwayMinutes = table.Column<int>(type: "int", nullable: true),
                    SourceId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    SourceRef = table.Column<string>(type: "nvarchar(500)", maxLength: 500, nullable: true),
                    IsEstimated = table.Column<bool>(type: "bit", nullable: false),
                    IsSynthetic = table.Column<bool>(type: "bit", nullable: false),
                    RecordOrder = table.Column<int>(type: "int", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_TransitRoutes", x => x.Id);
                    table.ForeignKey(
                        name: "FK_TransitRoutes_Sources_SourceId",
                        column: x => x.SourceId,
                        principalTable: "Sources",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_TransitRoutes_Stations_FromStationId",
                        column: x => x.FromStationId,
                        principalTable: "Stations",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_TransitRoutes_Stations_ToStationId",
                        column: x => x.ToStationId,
                        principalTable: "Stations",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_TransitRoutes_TransitLines_LineId",
                        column: x => x.LineId,
                        principalTable: "TransitLines",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "ScheduledStops",
                columns: table => new
                {
                    TripId = table.Column<string>(type: "nvarchar(200)", maxLength: 200, nullable: false),
                    StopSequence = table.Column<int>(type: "int", nullable: false),
                    StationId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    ArrivalTime = table.Column<string>(type: "nvarchar(8)", maxLength: 8, nullable: true),
                    DepartureTime = table.Column<string>(type: "nvarchar(8)", maxLength: 8, nullable: true),
                    StopHeadsign = table.Column<string>(type: "nvarchar(250)", maxLength: 250, nullable: true),
                    SourceId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    IsEstimated = table.Column<bool>(type: "bit", nullable: false),
                    IsSynthetic = table.Column<bool>(type: "bit", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_ScheduledStops", x => new { x.TripId, x.StopSequence });
                    table.ForeignKey(
                        name: "FK_ScheduledStops_ScheduledTrips_TripId",
                        column: x => x.TripId,
                        principalTable: "ScheduledTrips",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_ScheduledStops_Sources_SourceId",
                        column: x => x.SourceId,
                        principalTable: "Sources",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_ScheduledStops_Stations_StationId",
                        column: x => x.StationId,
                        principalTable: "Stations",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "TransitRouteServiceDays",
                columns: table => new
                {
                    RouteId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    Day = table.Column<string>(type: "nvarchar(3)", maxLength: 3, nullable: false),
                    RecordOrder = table.Column<int>(type: "int", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_TransitRouteServiceDays", x => new { x.RouteId, x.Day });
                    table.ForeignKey(
                        name: "FK_TransitRouteServiceDays_TransitRoutes_RouteId",
                        column: x => x.RouteId,
                        principalTable: "TransitRoutes",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateIndex(
                name: "IX_CalendarExceptions_ServiceDate",
                table: "CalendarExceptions",
                column: "ServiceDate");

            migrationBuilder.CreateIndex(
                name: "IX_CalendarExceptions_SourceId",
                table: "CalendarExceptions",
                column: "SourceId");

            migrationBuilder.CreateIndex(
                name: "IX_DemandObservations_LineId_ObservedAt",
                table: "DemandObservations",
                columns: new[] { "LineId", "ObservedAt" });

            migrationBuilder.CreateIndex(
                name: "IX_DemandObservations_SourceId",
                table: "DemandObservations",
                column: "SourceId");

            migrationBuilder.CreateIndex(
                name: "IX_DemandObservations_StationId_ObservedAt",
                table: "DemandObservations",
                columns: new[] { "StationId", "ObservedAt" });

            migrationBuilder.CreateIndex(
                name: "IX_DemandPredictions_ForecastRunId_LineId_TargetStart",
                table: "DemandPredictions",
                columns: new[] { "ForecastRunId", "LineId", "TargetStart" },
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_DemandPredictions_LineId_TargetStart",
                table: "DemandPredictions",
                columns: new[] { "LineId", "TargetStart" });

            migrationBuilder.CreateIndex(
                name: "IX_DemandPredictions_SourceId",
                table: "DemandPredictions",
                column: "SourceId");

            migrationBuilder.CreateIndex(
                name: "IX_FareProducts_SourceId",
                table: "FareProducts",
                column: "SourceId");

            migrationBuilder.CreateIndex(
                name: "IX_FareRules_FareProductId",
                table: "FareRules",
                column: "FareProductId");

            migrationBuilder.CreateIndex(
                name: "IX_FareRules_LineId_OriginZone_DestinationZone",
                table: "FareRules",
                columns: new[] { "LineId", "OriginZone", "DestinationZone" });

            migrationBuilder.CreateIndex(
                name: "IX_FareRules_SourceId",
                table: "FareRules",
                column: "SourceId");

            migrationBuilder.CreateIndex(
                name: "IX_ForecastRuns_GeneratedAt",
                table: "ForecastRuns",
                column: "GeneratedAt");

            migrationBuilder.CreateIndex(
                name: "IX_ForecastRuns_SourceId",
                table: "ForecastRuns",
                column: "SourceId");

            migrationBuilder.CreateIndex(
                name: "IX_LineShapePoints_SourceId",
                table: "LineShapePoints",
                column: "SourceId");

            migrationBuilder.CreateIndex(
                name: "IX_LineStops_SourceId",
                table: "LineStops",
                column: "SourceId");

            migrationBuilder.CreateIndex(
                name: "IX_LineStops_StationId",
                table: "LineStops",
                column: "StationId");

            migrationBuilder.CreateIndex(
                name: "IX_ScheduledStops_SourceId",
                table: "ScheduledStops",
                column: "SourceId");

            migrationBuilder.CreateIndex(
                name: "IX_ScheduledStops_StationId_TripId",
                table: "ScheduledStops",
                columns: new[] { "StationId", "TripId" });

            migrationBuilder.CreateIndex(
                name: "IX_ScheduledTrips_LineId_ServiceId",
                table: "ScheduledTrips",
                columns: new[] { "LineId", "ServiceId" });

            migrationBuilder.CreateIndex(
                name: "IX_ScheduledTrips_ServiceId",
                table: "ScheduledTrips",
                column: "ServiceId");

            migrationBuilder.CreateIndex(
                name: "IX_ScheduledTrips_SourceId",
                table: "ScheduledTrips",
                column: "SourceId");

            migrationBuilder.CreateIndex(
                name: "IX_ServiceCalendars_SourceId",
                table: "ServiceCalendars",
                column: "SourceId");

            migrationBuilder.CreateIndex(
                name: "IX_ServiceCalendars_StartDate_EndDate",
                table: "ServiceCalendars",
                columns: new[] { "StartDate", "EndDate" });

            migrationBuilder.CreateIndex(
                name: "IX_Sources_RecordOrder",
                table: "Sources",
                column: "RecordOrder",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_StationExternalIds_SourceId",
                table: "StationExternalIds",
                column: "SourceId");

            migrationBuilder.CreateIndex(
                name: "IX_StationExternalIds_StationId",
                table: "StationExternalIds",
                column: "StationId");

            migrationBuilder.CreateIndex(
                name: "IX_Stations_Country_City",
                table: "Stations",
                columns: new[] { "Country", "City" });

            migrationBuilder.CreateIndex(
                name: "IX_Stations_RecordOrder",
                table: "Stations",
                column: "RecordOrder",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_Stations_SourceId",
                table: "Stations",
                column: "SourceId");

            migrationBuilder.CreateIndex(
                name: "IX_StationTransportTypes_SourceId",
                table: "StationTransportTypes",
                column: "SourceId");

            migrationBuilder.CreateIndex(
                name: "IX_StationTransportTypes_Type_StationId",
                table: "StationTransportTypes",
                columns: new[] { "Type", "StationId" });

            migrationBuilder.CreateIndex(
                name: "IX_Transfers_FromStationId_ToStationId",
                table: "Transfers",
                columns: new[] { "FromStationId", "ToStationId" },
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_Transfers_SourceId",
                table: "Transfers",
                column: "SourceId");

            migrationBuilder.CreateIndex(
                name: "IX_Transfers_ToStationId",
                table: "Transfers",
                column: "ToStationId");

            migrationBuilder.CreateIndex(
                name: "IX_TransitLines_Code",
                table: "TransitLines",
                column: "Code");

            migrationBuilder.CreateIndex(
                name: "IX_TransitLines_Country_City",
                table: "TransitLines",
                columns: new[] { "Country", "City" });

            migrationBuilder.CreateIndex(
                name: "IX_TransitLines_RecordOrder",
                table: "TransitLines",
                column: "RecordOrder",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_TransitLines_SourceId",
                table: "TransitLines",
                column: "SourceId");

            migrationBuilder.CreateIndex(
                name: "IX_TransitRoutes_FromStationId_ToStationId",
                table: "TransitRoutes",
                columns: new[] { "FromStationId", "ToStationId" });

            migrationBuilder.CreateIndex(
                name: "IX_TransitRoutes_LineId",
                table: "TransitRoutes",
                column: "LineId");

            migrationBuilder.CreateIndex(
                name: "IX_TransitRoutes_RecordOrder",
                table: "TransitRoutes",
                column: "RecordOrder",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_TransitRoutes_SourceId",
                table: "TransitRoutes",
                column: "SourceId");

            migrationBuilder.CreateIndex(
                name: "IX_TransitRoutes_ToStationId",
                table: "TransitRoutes",
                column: "ToStationId");

            migrationBuilder.CreateIndex(
                name: "IX_TransitRouteServiceDays_Day_RouteId",
                table: "TransitRouteServiceDays",
                columns: new[] { "Day", "RouteId" });
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "CalendarExceptions");

            migrationBuilder.DropTable(
                name: "DatasetPublications");

            migrationBuilder.DropTable(
                name: "DemandObservations");

            migrationBuilder.DropTable(
                name: "DemandPredictions");

            migrationBuilder.DropTable(
                name: "FareRules");

            migrationBuilder.DropTable(
                name: "LineShapePoints");

            migrationBuilder.DropTable(
                name: "LineStops");

            migrationBuilder.DropTable(
                name: "ScheduledStops");

            migrationBuilder.DropTable(
                name: "StationExternalIds");

            migrationBuilder.DropTable(
                name: "StationTransportTypes");

            migrationBuilder.DropTable(
                name: "Transfers");

            migrationBuilder.DropTable(
                name: "TransitRouteServiceDays");

            migrationBuilder.DropTable(
                name: "ForecastRuns");

            migrationBuilder.DropTable(
                name: "FareProducts");

            migrationBuilder.DropTable(
                name: "ScheduledTrips");

            migrationBuilder.DropTable(
                name: "TransitRoutes");

            migrationBuilder.DropTable(
                name: "ServiceCalendars");

            migrationBuilder.DropTable(
                name: "Stations");

            migrationBuilder.DropTable(
                name: "TransitLines");

            migrationBuilder.DropTable(
                name: "Sources");
        }
    }
}
