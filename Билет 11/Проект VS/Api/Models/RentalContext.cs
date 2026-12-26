using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using Microsoft.EntityFrameworkCore;

namespace Bilet11.Api;

// Автопрокат: отображение трёх существующих таблиц, без создания/изменения базы.
[Table("Автомобили", Schema = "dbo")]
public sealed class Car : IRow
{
    [Key, DatabaseGenerated(DatabaseGeneratedOption.Identity), Column("id")]
    public int Id { get; set; }
    [Column("brand"), MaxLength(100)]
    public string Brand { get; set; } = "";
    [Column("cost"), Precision(12, 2)]
    public decimal Cost { get; set; }
    [Column("rental_cost"), Precision(12, 2)]
    public decimal RentalCost { get; set; }
    [Column("type"), MaxLength(80)]
    public string Type { get; set; } = "";
    [Column("photo", TypeName = "varbinary(max)")]
    public byte[] Photo { get; set; } = [];
}

[Table("Клиенты", Schema = "dbo")]
public sealed class RentalClient : IRow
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
    [Column("photo", TypeName = "varbinary(max)")]
    public byte[] Photo { get; set; } = [];
}

[Table("Выданные автомобили", Schema = "dbo")]
public sealed class Rental : IRow
{
    [Key, DatabaseGenerated(DatabaseGeneratedOption.Identity), Column("id")]
    public int Id { get; set; }
    [Column("car_id")]
    public int CarId { get; set; }
    [Column("client_id")]
    public int ClientId { get; set; }
    [Column("issue_date", TypeName = "date")]
    public DateOnly IssueDate { get; set; }
    [Column("return_date", TypeName = "date")]
    public DateOnly ReturnDate { get; set; }
}

public sealed class RentalContext(DbContextOptions<RentalContext> options) : DbContext(options)
{
    public DbSet<Car> Cars => Set<Car>();
    public DbSet<RentalClient> Clients => Set<RentalClient>();
    public DbSet<Rental> Rentals => Set<Rental>();

    protected override void OnModelCreating(ModelBuilder model)
    {
        model.Entity<Rental>().HasOne<Car>().WithMany()
            .HasForeignKey(x => x.CarId).OnDelete(DeleteBehavior.NoAction);
        model.Entity<Rental>().HasOne<RentalClient>().WithMany()
            .HasForeignKey(x => x.ClientId).OnDelete(DeleteBehavior.NoAction);
    }
}
