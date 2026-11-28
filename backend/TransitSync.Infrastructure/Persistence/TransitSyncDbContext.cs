using Microsoft.EntityFrameworkCore;
using Microsoft.AspNetCore.Identity.EntityFrameworkCore;
using TransitSync.Domain.Demand;
using TransitSync.Domain.Feedback;
using TransitSync.Domain.TransitData;
using TransitSync.Infrastructure.Identity;

namespace TransitSync.Infrastructure.Persistence;

public sealed class TransitSyncDbContext(DbContextOptions<TransitSyncDbContext> options) : IdentityDbContext<TransitSyncUser>(options)
{
    public DbSet<TransitDatasetPublication> DatasetPublications => Set<TransitDatasetPublication>();
    public DbSet<TransitSource> Sources => Set<TransitSource>();
    public DbSet<Station> Stations => Set<Station>();
    public DbSet<StationTransportType> StationTransportTypes => Set<StationTransportType>();
    public DbSet<StationExternalId> StationExternalIds => Set<StationExternalId>();
    public DbSet<TransitLineExternalId> TransitLineExternalIds => Set<TransitLineExternalId>();
    public DbSet<TransitLine> TransitLines => Set<TransitLine>();
    public DbSet<LineStop> LineStops => Set<LineStop>();
    public DbSet<LineShapePoint> LineShapePoints => Set<LineShapePoint>();
    public DbSet<TransitRoute> TransitRoutes => Set<TransitRoute>();
    public DbSet<TransitRouteServiceDay> TransitRouteServiceDays => Set<TransitRouteServiceDay>();
    public DbSet<ServiceCalendar> ServiceCalendars => Set<ServiceCalendar>();
    public DbSet<CalendarException> CalendarExceptions => Set<CalendarException>();
    public DbSet<ScheduledTrip> ScheduledTrips => Set<ScheduledTrip>();
    public DbSet<ScheduledStop> ScheduledStops => Set<ScheduledStop>();
    public DbSet<Transfer> Transfers => Set<Transfer>();
    public DbSet<FareProduct> FareProducts => Set<FareProduct>();
    public DbSet<FareRule> FareRules => Set<FareRule>();
    public DbSet<DemandObservation> DemandObservations => Set<DemandObservation>();
    public DbSet<ForecastRun> ForecastRuns => Set<ForecastRun>();
    public DbSet<DemandPrediction> DemandPredictions => Set<DemandPrediction>();
    public DbSet<PassengerFeedback> PassengerFeedback => Set<PassengerFeedback>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        modelBuilder.Entity<TransitDatasetPublication>(entity =>
        {
            entity.ToTable("DatasetPublications");
            entity.HasKey(x => x.Id);
            entity.Property(x => x.Id).ValueGeneratedNever();
            entity.Property(x => x.SchemaVersion).HasMaxLength(32).IsRequired();
            entity.Property(x => x.DatasetId).HasMaxLength(120).IsRequired();
            entity.Property(x => x.GeneratedAt).HasMaxLength(40).IsRequired();
            entity.Property(x => x.Generator).HasMaxLength(250);
        });

        modelBuilder.Entity<TransitSource>(entity =>
        {
            entity.ToTable("Sources");
            entity.HasKey(x => x.Id);
            entity.Property(x => x.Id).HasMaxLength(160);
            entity.Property(x => x.Name).HasMaxLength(250).IsRequired();
            entity.Property(x => x.Publisher).HasMaxLength(250).IsRequired();
            entity.Property(x => x.Url).HasMaxLength(1000).IsRequired();
            entity.Property(x => x.License).HasMaxLength(1000).IsRequired();
            entity.Property(x => x.Type).HasMaxLength(32).IsRequired();
            entity.Property(x => x.RetrievedAt).HasMaxLength(32).IsRequired();
            entity.Property(x => x.Notes).HasMaxLength(2000);
            entity.Property(x => x.IsDatasetSource).HasDefaultValue(false).IsRequired();
            entity.HasData(new TransitSource
            {
                Id = "passenger-app",
                Name = "TransitSync Passenger App",
                Publisher = "TransitSync",
                Url = "urn:transitsync:passenger-app",
                License = "Internal application data",
                Type = "application",
                RetrievedAt = "not-applicable",
                Notes = null,
                RecordOrder = -1,
                IsDatasetSource = false
            });
        });

        modelBuilder.Entity<Station>(entity =>
        {
            entity.ToTable("Stations");
            entity.HasKey(x => x.Id);
            entity.Property(x => x.Id).HasMaxLength(160);
            entity.Property(x => x.NameAr).HasMaxLength(300).IsRequired();
            entity.Property(x => x.NameEn).HasMaxLength(300).IsRequired();
            entity.Property(x => x.City).HasMaxLength(120).IsRequired();
            entity.Property(x => x.Country).HasMaxLength(2).IsRequired();
            entity.Property(x => x.Latitude).HasPrecision(10, 7);
            entity.Property(x => x.Longitude).HasPrecision(10, 7);
            entity.Property(x => x.SourceId).HasMaxLength(160).IsRequired();
            entity.Property(x => x.SourceRef).HasMaxLength(500);
            entity.HasIndex(x => new { x.Country, x.City });
            entity.HasIndex(x => x.SourceId);
            entity.HasIndex(x => x.RecordOrder).IsUnique();
            entity.HasOne<TransitSource>().WithMany().HasForeignKey(x => x.SourceId).OnDelete(DeleteBehavior.Restrict);
        });

        modelBuilder.Entity<StationTransportType>(entity =>
        {
            entity.ToTable("StationTransportTypes");
            entity.HasKey(x => new { x.StationId, x.Type });
            entity.Property(x => x.StationId).HasMaxLength(160);
            entity.Property(x => x.Type).HasMaxLength(32);
            entity.Property(x => x.SourceId).HasMaxLength(160).IsRequired();
            entity.HasIndex(x => new { x.Type, x.StationId });
            entity.HasIndex(x => x.SourceId);
            entity.HasOne<Station>().WithMany().HasForeignKey(x => x.StationId).OnDelete(DeleteBehavior.Restrict);
            entity.HasOne<TransitSource>().WithMany().HasForeignKey(x => x.SourceId).OnDelete(DeleteBehavior.Restrict);
        });

        modelBuilder.Entity<StationExternalId>(entity =>
        {
            entity.ToTable("StationExternalIds");
            entity.HasKey(x => new { x.Namespace, x.ExternalId });
            entity.Property(x => x.Namespace).HasMaxLength(80);
            entity.Property(x => x.ExternalId).HasMaxLength(200);
            entity.Property(x => x.StationId).HasMaxLength(160).IsRequired();
            entity.Property(x => x.SourceId).HasMaxLength(160).IsRequired();
            entity.HasIndex(x => x.StationId);
            entity.HasIndex(x => x.SourceId);
            entity.HasOne<Station>().WithMany().HasForeignKey(x => x.StationId).OnDelete(DeleteBehavior.Restrict);
            entity.HasOne<TransitSource>().WithMany().HasForeignKey(x => x.SourceId).OnDelete(DeleteBehavior.Restrict);
        });

        modelBuilder.Entity<TransitLineExternalId>(entity =>
        {
            entity.ToTable("TransitLineExternalIds");
            entity.HasKey(x => new { x.Namespace, x.ExternalId });
            entity.Property(x => x.Namespace).HasMaxLength(80);
            entity.Property(x => x.ExternalId).HasMaxLength(200);
            entity.Property(x => x.LineId).HasMaxLength(160).IsRequired();
            entity.Property(x => x.SourceId).HasMaxLength(160).IsRequired();
            entity.HasIndex(x => x.LineId);
            entity.HasIndex(x => x.SourceId);
            entity.HasOne<TransitLine>().WithMany().HasForeignKey(x => x.LineId).OnDelete(DeleteBehavior.Restrict);
            entity.HasOne<TransitSource>().WithMany().HasForeignKey(x => x.SourceId).OnDelete(DeleteBehavior.Restrict);
        });

        modelBuilder.Entity<TransitLine>(entity =>
        {
            entity.ToTable("TransitLines");
            entity.HasKey(x => x.Id);
            entity.Property(x => x.Id).HasMaxLength(160);
            entity.Property(x => x.Code).HasMaxLength(80);
            entity.Property(x => x.NameAr).HasMaxLength(300).IsRequired();
            entity.Property(x => x.NameEn).HasMaxLength(300).IsRequired();
            entity.Property(x => x.TransportType).HasMaxLength(32).IsRequired();
            entity.Property(x => x.Company).HasMaxLength(250).IsRequired();
            entity.Property(x => x.City).HasMaxLength(120).IsRequired();
            entity.Property(x => x.Country).HasMaxLength(2).IsRequired();
            entity.Property(x => x.SourceId).HasMaxLength(160).IsRequired();
            entity.Property(x => x.SourceRef).HasMaxLength(500);
            entity.Property(x => x.Notes).HasMaxLength(2000);
            entity.HasIndex(x => new { x.Country, x.City });
            entity.HasIndex(x => x.Code);
            entity.HasIndex(x => x.SourceId);
            entity.HasIndex(x => x.RecordOrder).IsUnique();
            entity.HasOne<TransitSource>().WithMany().HasForeignKey(x => x.SourceId).OnDelete(DeleteBehavior.Restrict);
        });

        modelBuilder.Entity<LineStop>(entity =>
        {
            entity.ToTable("LineStops");
            entity.HasKey(x => new { x.LineId, x.StopSequence });
            entity.Property(x => x.LineId).HasMaxLength(160);
            entity.Property(x => x.StationId).HasMaxLength(160).IsRequired();
            entity.Property(x => x.SourceId).HasMaxLength(160).IsRequired();
            entity.HasIndex(x => x.StationId);
            entity.HasIndex(x => x.SourceId);
            entity.HasOne<TransitLine>().WithMany().HasForeignKey(x => x.LineId).OnDelete(DeleteBehavior.Restrict);
            entity.HasOne<Station>().WithMany().HasForeignKey(x => x.StationId).OnDelete(DeleteBehavior.Restrict);
            entity.HasOne<TransitSource>().WithMany().HasForeignKey(x => x.SourceId).OnDelete(DeleteBehavior.Restrict);
        });

        modelBuilder.Entity<LineShapePoint>(entity =>
        {
            entity.ToTable("LineShapePoints");
            entity.HasKey(x => new { x.LineId, x.PointSequence });
            entity.Property(x => x.LineId).HasMaxLength(160);
            entity.Property(x => x.Latitude).HasPrecision(10, 7);
            entity.Property(x => x.Longitude).HasPrecision(10, 7);
            entity.Property(x => x.SourceId).HasMaxLength(160).IsRequired();
            entity.HasOne<TransitLine>().WithMany().HasForeignKey(x => x.LineId).OnDelete(DeleteBehavior.Restrict);
            entity.HasOne<TransitSource>().WithMany().HasForeignKey(x => x.SourceId).OnDelete(DeleteBehavior.Restrict);
        });

        modelBuilder.Entity<TransitRoute>(entity =>
        {
            entity.ToTable("TransitRoutes");
            entity.HasKey(x => x.Id);
            entity.Property(x => x.Id).HasMaxLength(160);
            entity.Property(x => x.LineId).HasMaxLength(160);
            entity.Property(x => x.FromStationId).HasMaxLength(160).IsRequired();
            entity.Property(x => x.ToStationId).HasMaxLength(160).IsRequired();
            entity.Property(x => x.TransportType).HasMaxLength(32).IsRequired();
            entity.Property(x => x.Company).HasMaxLength(250).IsRequired();
            entity.Property(x => x.Departure).HasMaxLength(8).IsRequired();
            entity.Property(x => x.Arrival).HasMaxLength(8).IsRequired();
            entity.Property(x => x.SourceId).HasMaxLength(160).IsRequired();
            entity.Property(x => x.SourceRef).HasMaxLength(500);
            entity.HasIndex(x => new { x.FromStationId, x.ToStationId });
            entity.HasIndex(x => x.LineId);
            entity.HasIndex(x => x.SourceId);
            entity.HasIndex(x => x.RecordOrder).IsUnique();
            entity.HasOne<TransitLine>().WithMany().HasForeignKey(x => x.LineId).OnDelete(DeleteBehavior.Restrict);
            entity.HasOne<Station>().WithMany().HasForeignKey(x => x.FromStationId).OnDelete(DeleteBehavior.Restrict);
            entity.HasOne<Station>().WithMany().HasForeignKey(x => x.ToStationId).OnDelete(DeleteBehavior.Restrict);
            entity.HasOne<TransitSource>().WithMany().HasForeignKey(x => x.SourceId).OnDelete(DeleteBehavior.Restrict);
        });

        modelBuilder.Entity<TransitRouteServiceDay>(entity =>
        {
            entity.ToTable("TransitRouteServiceDays");
            entity.HasKey(x => new { x.RouteId, x.Day });
            entity.Property(x => x.RouteId).HasMaxLength(160);
            entity.Property(x => x.Day).HasMaxLength(3);
            entity.HasIndex(x => new { x.Day, x.RouteId });
            entity.HasOne<TransitRoute>().WithMany().HasForeignKey(x => x.RouteId).OnDelete(DeleteBehavior.Restrict);
        });

        modelBuilder.Entity<ServiceCalendar>(entity =>
        {
            entity.ToTable("ServiceCalendars");
            entity.HasKey(x => x.Id);
            entity.Property(x => x.Id).HasMaxLength(160);
            entity.Property(x => x.SourceId).HasMaxLength(160).IsRequired();
            entity.HasIndex(x => new { x.StartDate, x.EndDate });
            entity.HasIndex(x => x.SourceId);
            entity.HasOne<TransitSource>().WithMany().HasForeignKey(x => x.SourceId).OnDelete(DeleteBehavior.Restrict);
        });

        modelBuilder.Entity<CalendarException>(entity =>
        {
            entity.ToTable("CalendarExceptions");
            entity.HasKey(x => new { x.ServiceId, x.ServiceDate });
            entity.Property(x => x.ServiceId).HasMaxLength(160);
            entity.Property(x => x.ExceptionType).HasMaxLength(16).IsRequired();
            entity.Property(x => x.SourceId).HasMaxLength(160).IsRequired();
            entity.HasIndex(x => x.ServiceDate);
            entity.HasIndex(x => x.SourceId);
            entity.HasOne<ServiceCalendar>().WithMany().HasForeignKey(x => x.ServiceId).OnDelete(DeleteBehavior.Restrict);
            entity.HasOne<TransitSource>().WithMany().HasForeignKey(x => x.SourceId).OnDelete(DeleteBehavior.Restrict);
        });

        modelBuilder.Entity<ScheduledTrip>(entity =>
        {
            entity.ToTable("ScheduledTrips");
            entity.HasKey(x => x.Id);
            entity.Property(x => x.Id).HasMaxLength(200);
            entity.Property(x => x.LineId).HasMaxLength(160).IsRequired();
            entity.Property(x => x.ServiceId).HasMaxLength(160).IsRequired();
            entity.Property(x => x.HeadSign).HasMaxLength(250);
            entity.Property(x => x.Direction).HasMaxLength(16);
            entity.Property(x => x.SourceId).HasMaxLength(160).IsRequired();
            entity.HasIndex(x => new { x.LineId, x.ServiceId });
            entity.HasIndex(x => x.SourceId);
            entity.HasOne<TransitLine>().WithMany().HasForeignKey(x => x.LineId).OnDelete(DeleteBehavior.Restrict);
            entity.HasOne<ServiceCalendar>().WithMany().HasForeignKey(x => x.ServiceId).OnDelete(DeleteBehavior.Restrict);
            entity.HasOne<TransitSource>().WithMany().HasForeignKey(x => x.SourceId).OnDelete(DeleteBehavior.Restrict);
        });

        modelBuilder.Entity<ScheduledStop>(entity =>
        {
            entity.ToTable("ScheduledStops");
            entity.HasKey(x => new { x.TripId, x.StopSequence });
            entity.Property(x => x.TripId).HasMaxLength(200);
            entity.Property(x => x.StationId).HasMaxLength(160).IsRequired();
            entity.Property(x => x.ArrivalTime).HasMaxLength(8);
            entity.Property(x => x.DepartureTime).HasMaxLength(8);
            entity.Property(x => x.StopHeadsign).HasMaxLength(250);
            entity.Property(x => x.SourceId).HasMaxLength(160).IsRequired();
            entity.HasIndex(x => new { x.StationId, x.TripId });
            entity.HasIndex(x => x.SourceId);
            entity.HasOne<ScheduledTrip>().WithMany().HasForeignKey(x => x.TripId).OnDelete(DeleteBehavior.Restrict);
            entity.HasOne<Station>().WithMany().HasForeignKey(x => x.StationId).OnDelete(DeleteBehavior.Restrict);
            entity.HasOne<TransitSource>().WithMany().HasForeignKey(x => x.SourceId).OnDelete(DeleteBehavior.Restrict);
        });

        modelBuilder.Entity<Transfer>(entity =>
        {
            entity.ToTable("Transfers");
            entity.HasKey(x => x.Id);
            entity.Property(x => x.FromStationId).HasMaxLength(160).IsRequired();
            entity.Property(x => x.ToStationId).HasMaxLength(160).IsRequired();
            entity.Property(x => x.WalkingDistanceMeters).HasPrecision(9, 2);
            entity.Property(x => x.SourceId).HasMaxLength(160).IsRequired();
            entity.HasIndex(x => new { x.FromStationId, x.ToStationId }).IsUnique();
            entity.HasIndex(x => x.SourceId);
            entity.HasOne<Station>().WithMany().HasForeignKey(x => x.FromStationId).OnDelete(DeleteBehavior.Restrict);
            entity.HasOne<Station>().WithMany().HasForeignKey(x => x.ToStationId).OnDelete(DeleteBehavior.Restrict);
            entity.HasOne<TransitSource>().WithMany().HasForeignKey(x => x.SourceId).OnDelete(DeleteBehavior.Restrict);
        });

        modelBuilder.Entity<FareProduct>(entity =>
        {
            entity.ToTable("FareProducts");
            entity.HasKey(x => x.Id);
            entity.Property(x => x.Id).HasMaxLength(160);
            entity.Property(x => x.Name).HasMaxLength(200).IsRequired();
            entity.Property(x => x.CurrencyCode).HasMaxLength(3).IsRequired();
            entity.Property(x => x.Amount).HasPrecision(12, 2);
            entity.Property(x => x.SourceId).HasMaxLength(160).IsRequired();
            entity.HasIndex(x => x.SourceId);
            entity.HasOne<TransitSource>().WithMany().HasForeignKey(x => x.SourceId).OnDelete(DeleteBehavior.Restrict);
        });

        modelBuilder.Entity<FareRule>(entity =>
        {
            entity.ToTable("FareRules");
            entity.HasKey(x => x.Id);
            entity.Property(x => x.FareProductId).HasMaxLength(160).IsRequired();
            entity.Property(x => x.LineId).HasMaxLength(160);
            entity.Property(x => x.OriginZone).HasMaxLength(100);
            entity.Property(x => x.DestinationZone).HasMaxLength(100);
            entity.Property(x => x.SourceId).HasMaxLength(160).IsRequired();
            entity.HasIndex(x => new { x.LineId, x.OriginZone, x.DestinationZone });
            entity.HasIndex(x => x.SourceId);
            entity.HasOne<FareProduct>().WithMany().HasForeignKey(x => x.FareProductId).OnDelete(DeleteBehavior.Restrict);
            entity.HasOne<TransitLine>().WithMany().HasForeignKey(x => x.LineId).OnDelete(DeleteBehavior.Restrict);
            entity.HasOne<TransitSource>().WithMany().HasForeignKey(x => x.SourceId).OnDelete(DeleteBehavior.Restrict);
        });

        modelBuilder.Entity<DemandObservation>(entity =>
        {
            entity.ToTable("DemandObservations");
            entity.HasKey(x => x.Id);
            entity.Property(x => x.LineId).HasMaxLength(160).IsRequired();
            entity.Property(x => x.StationId).HasMaxLength(160);
            entity.Property(x => x.SourceId).HasMaxLength(160).IsRequired();
            entity.HasIndex(x => new { x.LineId, x.ObservedAt });
            entity.HasIndex(x => new { x.StationId, x.ObservedAt });
            entity.HasIndex(x => x.SourceId);
            entity.HasOne<TransitLine>().WithMany().HasForeignKey(x => x.LineId).OnDelete(DeleteBehavior.Restrict);
            entity.HasOne<Station>().WithMany().HasForeignKey(x => x.StationId).OnDelete(DeleteBehavior.Restrict);
            entity.HasOne<TransitSource>().WithMany().HasForeignKey(x => x.SourceId).OnDelete(DeleteBehavior.Restrict);
        });

        modelBuilder.Entity<ForecastRun>(entity =>
        {
            entity.ToTable("ForecastRuns");
            entity.HasKey(x => x.Id);
            entity.Property(x => x.Id).HasMaxLength(160);
            entity.Property(x => x.ModelName).HasMaxLength(120).IsRequired();
            entity.Property(x => x.ModelVersion).HasMaxLength(80).IsRequired();
            entity.Property(x => x.MeanAbsoluteError).HasPrecision(12, 4);
            entity.Property(x => x.RootMeanSquaredError).HasPrecision(12, 4);
            entity.Property(x => x.WeightedAbsolutePercentageError).HasPrecision(9, 6);
            entity.Property(x => x.SourceId).HasMaxLength(160).IsRequired();
            entity.HasIndex(x => x.GeneratedAt);
            entity.HasIndex(x => x.SourceId);
            entity.HasOne<TransitSource>().WithMany().HasForeignKey(x => x.SourceId).OnDelete(DeleteBehavior.Restrict);
        });

        modelBuilder.Entity<DemandPrediction>(entity =>
        {
            entity.ToTable("DemandPredictions");
            entity.HasKey(x => x.Id);
            entity.Property(x => x.ForecastRunId).HasMaxLength(160).IsRequired();
            entity.Property(x => x.LineId).HasMaxLength(160).IsRequired();
            entity.Property(x => x.CrowdLabel).HasMaxLength(24).IsRequired();
            entity.Property(x => x.Confidence).HasPrecision(6, 5);
            entity.Property(x => x.SourceId).HasMaxLength(160).IsRequired();
            entity.HasIndex(x => new { x.LineId, x.TargetStart });
            entity.HasIndex(x => new { x.ForecastRunId, x.LineId, x.TargetStart }).IsUnique();
            entity.HasIndex(x => x.SourceId);
            entity.HasOne<ForecastRun>().WithMany().HasForeignKey(x => x.ForecastRunId).OnDelete(DeleteBehavior.Restrict);
            entity.HasOne<TransitLine>().WithMany().HasForeignKey(x => x.LineId).OnDelete(DeleteBehavior.Restrict);
            entity.HasOne<TransitSource>().WithMany().HasForeignKey(x => x.SourceId).OnDelete(DeleteBehavior.Restrict);
        });

        modelBuilder.Entity<PassengerFeedback>(entity =>
        {
            entity.ToTable("PassengerFeedback");
            entity.HasKey(x => x.Id);
            entity.Property(x => x.Id).HasMaxLength(120);
            entity.Property(x => x.TripId).HasMaxLength(200).IsRequired();
            entity.Property(x => x.FromStationId).HasMaxLength(160).IsRequired();
            entity.Property(x => x.ToStationId).HasMaxLength(160).IsRequired();
            entity.Property(x => x.StationId).HasMaxLength(160).IsRequired();
            entity.Property(x => x.RegionId).HasMaxLength(120).IsRequired();
            entity.Property(x => x.LineId).HasMaxLength(160);
            entity.Property(x => x.DriverFeedback).HasMaxLength(32).IsRequired();
            entity.Property(x => x.Issue).HasMaxLength(48).IsRequired();
            entity.Property(x => x.Note).HasMaxLength(2000);
            entity.Property(x => x.ConsentVersion).HasMaxLength(80).IsRequired();
            entity.Property(x => x.SourceId).HasMaxLength(160).IsRequired();
            entity.HasIndex(x => new { x.StationId, x.SubmittedAt });
            entity.HasIndex(x => x.TripId);
            entity.HasOne<Station>().WithMany().HasForeignKey(x => x.FromStationId).OnDelete(DeleteBehavior.Restrict);
            entity.HasOne<Station>().WithMany().HasForeignKey(x => x.ToStationId).OnDelete(DeleteBehavior.Restrict);
            entity.HasOne<Station>().WithMany().HasForeignKey(x => x.StationId).OnDelete(DeleteBehavior.Restrict);
            entity.HasOne<TransitLine>().WithMany().HasForeignKey(x => x.LineId).OnDelete(DeleteBehavior.Restrict);
            entity.HasOne<TransitSource>().WithMany().HasForeignKey(x => x.SourceId).OnDelete(DeleteBehavior.Restrict);
        });
    }
}
