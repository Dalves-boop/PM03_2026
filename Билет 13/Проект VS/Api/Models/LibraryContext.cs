using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using Microsoft.EntityFrameworkCore;

namespace Bilet13.Api;

// Библиотека: отображение трёх существующих таблиц, без создания/изменения базы.
[Table("Книги", Schema = "dbo")]
public sealed class Book : IRow
{
    [Key, DatabaseGenerated(DatabaseGeneratedOption.Identity), Column("id")]
    public int Id { get; set; }
    [Column("title"), MaxLength(200)]
    public string Title { get; set; } = "";
    [Column("author"), MaxLength(200)]
    public string Author { get; set; } = "";
    [Column("deposit"), Precision(12, 2)]
    public decimal Deposit { get; set; }
    [Column("rental_cost"), Precision(12, 2)]
    public decimal RentalCost { get; set; }
    [Column("genre"), MaxLength(100)]
    public string Genre { get; set; } = "";
}

[Table("Читатели", Schema = "dbo")]
public sealed class Reader : IRow
{
    [Key, DatabaseGenerated(DatabaseGeneratedOption.Identity), Column("id")]
    public int Id { get; set; }
    [Column("surname"), MaxLength(100)]
    public string Surname { get; set; } = "";
    [Column("first_name"), MaxLength(100)]
    public string FirstName { get; set; } = "";
    [Column("patronymic"), MaxLength(100)]
    public string Patronymic { get; set; } = "";
    [Column("date_birth", TypeName = "date")]
    public DateOnly DateBirth { get; set; }
    [Column("address"), MaxLength(240)]
    public string Address { get; set; } = "";
    [Column("phone"), MaxLength(32)]
    public string Phone { get; set; } = "";
}

[Table("Выданные книги", Schema = "dbo")]
public sealed class Loan : IRow
{
    [Key, DatabaseGenerated(DatabaseGeneratedOption.Identity), Column("id")]
    public int Id { get; set; }
    [Column("book_id")]
    public int BookId { get; set; }
    [Column("reader_id")]
    public int ReaderId { get; set; }
    [Column("issue_date", TypeName = "date")]
    public DateOnly IssueDate { get; set; }
    [Column("return_date", TypeName = "date")]
    public DateOnly ReturnDate { get; set; }
}

public sealed class LibraryContext(DbContextOptions<LibraryContext> options) : DbContext(options)
{
    public DbSet<Book> Books => Set<Book>();
    public DbSet<Reader> Readers => Set<Reader>();
    public DbSet<Loan> Loans => Set<Loan>();

    protected override void OnModelCreating(ModelBuilder model)
    {
        model.Entity<Loan>().HasOne<Book>().WithMany()
            .HasForeignKey(x => x.BookId).OnDelete(DeleteBehavior.NoAction);
        model.Entity<Loan>().HasOne<Reader>().WithMany()
            .HasForeignKey(x => x.ReaderId).OnDelete(DeleteBehavior.NoAction);
    }
}
