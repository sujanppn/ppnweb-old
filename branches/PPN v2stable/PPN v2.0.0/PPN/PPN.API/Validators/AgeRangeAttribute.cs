using System;
using System.ComponentModel.DataAnnotations;
using PPN.API.Extensions;

namespace PPN.API.Validators
{
    public class AgeRangeAttribute : ValidationAttribute
    {
        private readonly int _lowAge;
        private readonly int _highAge;
        public AgeRangeAttribute(int lowAge, int highAge)
        {
            _lowAge = lowAge;
            _highAge = highAge;
            ErrorMessage = "{0} must be between {1} and {2}.";
        }

        protected override ValidationResult IsValid(object value, ValidationContext validationContext)
        {
            if (!(value is DateTime))
            {
                return new ValidationResult(FormatErrorMessage(validationContext.MemberName));
              //  throw new ValidationException("AgeRange is only valid for DateTime properties.");
            }

            var birthdate = (DateTime)value;
            if (birthdate.Year == 0001)
            {
                var data = new ValidationResult(validationContext.DisplayName + " is required");
                return data;
                // return new ValidationResult(FormatErrorMessage(validationContext.DisplayName + " is required"));
            }

            if (birthdate.CalculateAge() < _lowAge || birthdate.CalculateAge() > _highAge)
            {
                return new ValidationResult(FormatErrorMessage(validationContext.MemberName));
            }
            return ValidationResult.Success;
        }

        public override string FormatErrorMessage(string name)
        {
            return string.Format(ErrorMessageString, name, _lowAge, _highAge);
        }
    }
}