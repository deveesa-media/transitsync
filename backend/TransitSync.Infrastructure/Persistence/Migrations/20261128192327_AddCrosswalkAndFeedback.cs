using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace TransitSync.Infrastructure.Persistence.Migrations
{
    /// <inheritdoc />
    public partial class AddCrosswalkAndFeedback : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "IX_Sources_RecordOrder",
                table: "Sources");

            migrationBuilder.AddColumn<bool>(
                name: "IsDatasetSource",
                table: "Sources",
                type: "bit",
                nullable: false,
                defaultValue: true);

            migrationBuilder.CreateTable(
                name: "PassengerFeedback",
                columns: table => new
                {
                    Id = table.Column<string>(type: "nvarchar(120)", maxLength: 120, nullable: false),
                    TripId = table.Column<string>(type: "nvarchar(200)", maxLength: 200, nullable: false),
                    FromStationId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    ToStationId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    StationId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    RegionId = table.Column<string>(type: "nvarchar(120)", maxLength: 120, nullable: false),
                    LineId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: true),
                    Rating = table.Column<int>(type: "int", nullable: false),
                    DriverFeedback = table.Column<string>(type: "nvarchar(32)", maxLength: 32, nullable: false),
                    Issue = table.Column<string>(type: "nvarchar(48)", maxLength: 48, nullable: false),
                    Note = table.Column<string>(type: "nvarchar(2000)", maxLength: 2000, nullable: true),
                    ReportedAt = table.Column<DateTimeOffset>(type: "datetimeoffset", nullable: false),
                    SubmittedAt = table.Column<DateTimeOffset>(type: "datetimeoffset", nullable: false),
                    ConsentVersion = table.Column<string>(type: "nvarchar(80)", maxLength: 80, nullable: false),
                    SourceId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    IsEstimated = table.Column<bool>(type: "bit", nullable: false),
                    IsSynthetic = table.Column<bool>(type: "bit", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_PassengerFeedback", x => x.Id);
                    table.ForeignKey(
                        name: "FK_PassengerFeedback_Sources_SourceId",
                        column: x => x.SourceId,
                        principalTable: "Sources",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_PassengerFeedback_Stations_FromStationId",
                        column: x => x.FromStationId,
                        principalTable: "Stations",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_PassengerFeedback_Stations_StationId",
                        column: x => x.StationId,
                        principalTable: "Stations",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_PassengerFeedback_Stations_ToStationId",
                        column: x => x.ToStationId,
                        principalTable: "Stations",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_PassengerFeedback_TransitLines_LineId",
                        column: x => x.LineId,
                        principalTable: "TransitLines",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "TransitLineExternalIds",
                columns: table => new
                {
                    Namespace = table.Column<string>(type: "nvarchar(80)", maxLength: 80, nullable: false),
                    ExternalId = table.Column<string>(type: "nvarchar(200)", maxLength: 200, nullable: false),
                    LineId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    SourceId = table.Column<string>(type: "nvarchar(160)", maxLength: 160, nullable: false),
                    IsEstimated = table.Column<bool>(type: "bit", nullable: false),
                    IsSynthetic = table.Column<bool>(type: "bit", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_TransitLineExternalIds", x => new { x.Namespace, x.ExternalId });
                    table.ForeignKey(
                        name: "FK_TransitLineExternalIds_Sources_SourceId",
                        column: x => x.SourceId,
                        principalTable: "Sources",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_TransitLineExternalIds_TransitLines_LineId",
                        column: x => x.LineId,
                        principalTable: "TransitLines",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.InsertData(
                table: "Sources",
                columns: new[] { "Id", "License", "Name", "Notes", "Publisher", "RecordOrder", "RetrievedAt", "Type", "Url" },
                values: new object[] { "passenger-app", "Internal application data", "TransitSync Passenger App", null, "TransitSync", -1, "not-applicable", "application", "urn:transitsync:passenger-app" });

            migrationBuilder.CreateIndex(
                name: "IX_PassengerFeedback_FromStationId",
                table: "PassengerFeedback",
                column: "FromStationId");

            migrationBuilder.CreateIndex(
                name: "IX_PassengerFeedback_LineId",
                table: "PassengerFeedback",
                column: "LineId");

            migrationBuilder.CreateIndex(
                name: "IX_PassengerFeedback_SourceId",
                table: "PassengerFeedback",
                column: "SourceId");

            migrationBuilder.CreateIndex(
                name: "IX_PassengerFeedback_StationId_SubmittedAt",
                table: "PassengerFeedback",
                columns: new[] { "StationId", "SubmittedAt" });

            migrationBuilder.CreateIndex(
                name: "IX_PassengerFeedback_ToStationId",
                table: "PassengerFeedback",
                column: "ToStationId");

            migrationBuilder.CreateIndex(
                name: "IX_PassengerFeedback_TripId",
                table: "PassengerFeedback",
                column: "TripId");

            migrationBuilder.CreateIndex(
                name: "IX_TransitLineExternalIds_LineId",
                table: "TransitLineExternalIds",
                column: "LineId");

            migrationBuilder.CreateIndex(
                name: "IX_TransitLineExternalIds_SourceId",
                table: "TransitLineExternalIds",
                column: "SourceId");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "PassengerFeedback");

            migrationBuilder.DropTable(
                name: "TransitLineExternalIds");

            migrationBuilder.DeleteData(
                table: "Sources",
                keyColumn: "Id",
                keyValue: "passenger-app");

            migrationBuilder.DropColumn(
                name: "IsDatasetSource",
                table: "Sources");

            migrationBuilder.CreateIndex(
                name: "IX_Sources_RecordOrder",
                table: "Sources",
                column: "RecordOrder",
                unique: true);
        }
    }
}
