using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using Microsoft.EntityFrameworkCore;

namespace Bilet09.Api;

// Турфирма: отображение трёх существующих таблиц, без создания/изменения базы.
[Table("Маршруты", Schema = "dbo")]
public sealed class TravelRoute : IRow
{
    [Key, DatabaseGenerated(DatabaseGeneratedOption.Identity), Column("id")]
    public int Id { get; set; }
    [Column("country"), MaxLength(100)]
    public string Country { get; set; } = "";
    [Column("climate"), MaxLength(100)]
    public string Climate { get; set; } = "";
    [Column("duration")]
    public int Duration { get; set; }
    [Column("hotel"), MaxLength(200)]
    public string Hotel { get; set; } = "";
    [Column("cost"), Precision(12, 2)]
    public decimal Cost { get; set; }
}

[Table("Клиенты", Schema = "dbo")]
public sealed class TravelClient : IRow
{
    [Key, DatabaseGenerated(DatabaseGeneratedOption.Identity), Column("id")]
    public int Id { get; set; }
    [Column("surname"), MaxLength(100)]
    public string Surname { get; set; } = "";
    [Column("first_name"), MaxLength(100)]
    public string FirstName { get; set; } = "";
    [Column("patronymic"), MaxLength(100)]
    public string Patronymic { get; set; } = "";
    [Column("address"), MaxLength(240)]
    public string Address { get; set; } = "";
    [Column("phone"), MaxLength(32)]
    public string Phone { get; set; } = "";
}

[Table("Путёвки", Schema = "dbo")]
public sealed class Tour : IRow
{
    [Key, DatabaseGenerated(DatabaseGeneratedOption.Identity), Column("id")]
    public int Id { get; set; }
    [Column("route_id")]
    public int RouteId { get; set; }
    [Column("client_id")]
    public int ClientId { get; set; }
    [Column("departure_date", TypeName = "date")]
    public DateOnly DepartureDate { get; set; }
    [Column("quantity")]
    public int Quantity { get; set; }
    [Column("discount"), Precision(5, 2)]
    public decimal Discount { get; set; }
}

public sealed class TravelContext(DbContextOptions<TravelContext> options) : DbContext(options)
{
    public DbSet<TravelRoute> Routes => Set<TravelRoute>();
    public DbSet<TravelClient> Clients => Set<TravelClient>();
    public DbSet<Tour> Tours => Set<Tour>();

    protected override void OnModelCreating(ModelBuilder model)
    {
        model.Entity<Tour>().HasOne<TravelRoute>().WithMany()
            .HasForeignKey(x => x.RouteId).OnDelete(DeleteBehavior.NoAction);
        model.Entity<Tour>().HasOne<TravelClient>().WithMany()
            .HasForeignKey(x => x.ClientId).OnDelete(DeleteBehavior.NoAction);
    }
}
