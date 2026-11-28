using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace TransitSync.Infrastructure.Persistence.Migrations
{
    /// <inheritdoc />
    public partial class CorrectDatasetSourceDefault : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AlterColumn<bool>(
                name: "IsDatasetSource",
                table: "Sources",
                type: "bit",
                nullable: false,
                defaultValue: false,
                oldClrType: typeof(bool),
                oldType: "bit",
                oldDefaultValue: true);

            migrationBuilder.UpdateData(
                table: "Sources",
                keyColumn: "Id",
                keyValue: "passenger-app",
                column: "IsDatasetSource",
                value: false);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AlterColumn<bool>(
                name: "IsDatasetSource",
                table: "Sources",
                type: "bit",
                nullable: false,
                defaultValue: true,
                oldClrType: typeof(bool),
                oldType: "bit",
                oldDefaultValue: false);

            migrationBuilder.UpdateData(
                table: "Sources",
                keyColumn: "Id",
                keyValue: "passenger-app",
                column: "IsDatasetSource",
                value: true);
        }
    }
}
