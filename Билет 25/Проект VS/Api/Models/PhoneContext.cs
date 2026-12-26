using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using Microsoft.EntityFrameworkCore;

namespace Bilet25.Api;

// Телефонная связь: отображение трёх существующих таблиц, без создания/изменения базы.
[Table("Абоненты", Schema = "dbo")]
public sealed class Subscriber : IRow
{
    [Key, DatabaseGenerated(DatabaseGeneratedOption.Identity), Column("id")]
    public int Id { get; set; }
    [Column("full_name"), MaxLength(200)]
    public string FullName { get; set; } = "";
    [Column("phone"), MaxLength(32)]
    public string Phone { get; set; } = "";
    [Column("inn"), MaxLength(12)]
    public string Inn { get; set; } = "";
    [Column("address"), MaxLength(240)]
    public string Address { get; set; } = "";
    [Column("bank_account"), MaxLength(20)]
    public string BankAccount { get; set; } = "";
}

[Table("Города", Schema = "dbo")]
public sealed class City : IRow
{
    [Key, DatabaseGenerated(DatabaseGeneratedOption.Identity), Column("id")]
    public int Id { get; set; }
    [Column("name"), MaxLength(120)]
    public string Name { get; set; } = "";
    [Column("day_rate"), Precision(12, 2)]
    public decimal DayRate { get; set; }
    [Column("night_rate"), Precision(12, 2)]
    public decimal NightRate { get; set; }
}

[Table("Переговоры", Schema = "dbo")]
public sealed class PhoneCall : IRow
{
    [Key, DatabaseGenerated(DatabaseGeneratedOption.Identity), Column("id")]
    public int Id { get; set; }
    [Column("subscriber_id")]
    public int SubscriberId { get; set; }
    [Column("city_id")]
    public int CityId { get; set; }
    [Column("date", TypeName = "date")]
    public DateOnly Date { get; set; }
    [Column("minutes")]
    public int Minutes { get; set; }
    [Column("time_of_day"), MaxLength(5)]
    public string TimeOfDay { get; set; } = "";
}

public sealed class PhoneContext(DbContextOptions<PhoneContext> options) : DbContext(options)
{
    public DbSet<Subscriber> Subscribers => Set<Subscriber>();
    public DbSet<City> Cities => Set<City>();
    public DbSet<PhoneCall> Calls => Set<PhoneCall>();

    protected override void OnModelCreating(ModelBuilder model)
    {
        model.Entity<Subscriber>().HasIndex(x => x.Phone).IsUnique();
        model.Entity<Subscriber>().HasIndex(x => x.Inn).IsUnique();
        model.Entity<City>().HasIndex(x => x.Name).IsUnique();
        model.Entity<PhoneCall>().HasOne<Subscriber>().WithMany()
            .HasForeignKey(x => x.SubscriberId).OnDelete(DeleteBehavior.NoAction);
        model.Entity<PhoneCall>().HasOne<City>().WithMany()
            .HasForeignKey(x => x.CityId).OnDelete(DeleteBehavior.NoAction);
    }
}
