using System;

namespace PPN.API.Extensions
{
  public static class DateTimeExtensions
  {
    public static int CalculateAge(this DateTime theDateTime)
    {
      // Bruteforce Age
      var age = DateTime.Today.Year - theDateTime.Year;
      if (theDateTime.AddYears(age) > DateTime.Today)
      {
        age--;
      }

      return age;
    }
  }
}