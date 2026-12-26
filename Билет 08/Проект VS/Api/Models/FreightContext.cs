using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using Microsoft.EntityFrameworkCore;

namespace Bilet08.Api;

// Грузоперевозки: отображение трёх существующих таблиц, без создания/изменения базы.
[Table("Маршруты", Schema = "dbo")]
public sealed class FreightRoute : IRow
{
    [Key, DatabaseGenerated(DatabaseGeneratedOption.Identity), Column("id")]
    public int Id { get; set; }
    [Column("name"), MaxLength(200)]
    public string Name { get; set; } = "";
    [Column("distance")]
    public int Distance { get; set; }
    [Column("days")]
    public int Days { get; set; }
    [Column("payment"), Precision(12, 2)]
    public decimal Payment { get; set; }
}

[Table("Водители", Schema = "dbo")]
public sealed class Driver : IRow
{
    [Key, DatabaseGenerated(DatabaseGeneratedOption.Identity), Column("id")]
    public int Id { get; set; }
    [Column("surname"), MaxLength(100)]
    public string Surname { get; set; } = "";
    [Column("first_name"), MaxLength(100)]
    public string FirstName { get; set; } = "";
    [Column("patronymic"), MaxLength(100)]
    public string Patronymic { get; set; } = "";
    [Column("experience")]
    public int Experience { get; set; }
}

[Table("Проделанная работа", Schema = "dbo")]
public sealed class Job : IRow
{
    [Key, DatabaseGenerated(DatabaseGeneratedOption.Identity), Column("id")]
    public int Id { get; set; }
    [Column("route_id")]
    public int RouteId { get; set; }
    [Column("driver_id")]
    public int DriverId { get; set; }
    [Column("departure_date", TypeName = "date")]
    public DateOnly DepartureDate { get; set; }
    [Column("return_date", TypeName = "date")]
    public DateOnly ReturnDate { get; set; }
    [Column("bonus"), Precision(12, 2)]
    public decimal Bonus { get; set; }
}

public sealed class FreightContext(DbContextOptions<FreightContext> options) : DbContext(options)
{
    public DbSet<FreightRoute> Routes => Set<FreightRoute>();
    public DbSet<Driver> Drivers => Set<Driver>();
    public DbSet<Job> Jobs => Set<Job>();

    protected override void OnModelCreating(ModelBuilder model)
    {
        model.Entity<Job>().HasOne<FreightRoute>().WithMany()
            .HasForeignKey(x => x.RouteId).OnDelete(DeleteBehavior.NoAction);
        model.Entity<Job>().HasOne<Driver>().WithMany()
            .HasForeignKey(x => x.DriverId).OnDelete(DeleteBehavior.NoAction);
    }
}
