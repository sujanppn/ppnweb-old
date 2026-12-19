using System;
using System.ComponentModel.DataAnnotations;
using System.Globalization;
using System.Reflection;
using System.Web;

namespace PPN.Entities.Validation
{

    public sealed class DateStartAttribute : ValidationAttribute
    {        
        public override bool IsValid(object value)
        {
            DateTime dateStart = (DateTime)value;
            // Meeting must start in the future time.
            return (dateStart > DateTime.Now);
        }
    }

    public sealed class DateEndAttribute : ValidationAttribute
    {
        public string DateStartProperty { get; set; }
        public override bool IsValid(object value)
        {
            // Get Value of the DateStart property


            string dateStartString = "";// Request[DateStartProperty];
            DateTime dateEnd = (DateTime)value;
            DateTime dateStart = DateTime.Parse(dateStartString);

            // Meeting start time must be before the end time
            return dateStart < dateEnd;
        }
    }

    public class DateFormatValidation : ValidationAttribute
    {
        //protected override bool IsValid(object value){
        //DateTime date;
        //var format = "0:dd/MM/yyyy HH:mm"
        //    bool parsed = DateTime.TryParseExact((string) value, format,
        //        CultureInfo.InvariantCulture, DateTimeStyles.None, out date);
        //if(!parsed)
        //    return false;
        //return true;
   // }
    }
    public class BeforeEndDateAttribute : ValidationAttribute
    {
        public string EndDatePropertyName { get; set; }
        public string StartDate { get; set; }


        protected override ValidationResult IsValid(object value, ValidationContext validationContext)
        {
            PropertyInfo endDateProperty = validationContext.ObjectType.GetProperty(EndDatePropertyName);

            DateTime endDate = (DateTime)endDateProperty.GetValue(validationContext.ObjectInstance, null);

            var startDate = DateTime.Parse(StartDate);

            // Do comparison
            // return ValidationResult.Success; // if success
            return new ValidationResult("Error"); // if fail
        }

    }
}
