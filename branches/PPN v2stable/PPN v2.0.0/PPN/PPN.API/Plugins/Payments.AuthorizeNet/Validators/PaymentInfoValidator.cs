using FluentValidation;
using PPN.API.Validators;

namespace PPN.API.Plugins.Payments.AuthorizeNet.Validators
{
    public class PaymentInfoValidator : BasePpnValidator<PaymentInfoModel>
    {
        public PaymentInfoValidator()
        {
            //useful links:
            //http://fluentvalidation.codeplex.com/wikipage?title=Custom&referringTitle=Documentation&ANCHOR#CustomValidator
            //http://benjii.me/2010/11/credit-card-validator-attribute-for-asp-net-mvc-3/

            //RuleFor(x => x.CardNumber).NotEmpty().WithMessage(localizationService.GetResource("Payment.CardNumber.Required"));
            //RuleFor(x => x.CardCode).NotEmpty().WithMessage(localizationService.GetResource("Payment.CardCode.Required"));

            RuleFor(x => x.CardholderName).NotEmpty().WithMessage("Payment.CardholderName.Required");
            RuleFor(x => x.CardNumber).IsCreditCard().WithMessage("Payment.CardNumber.Wrong");
            RuleFor(x => x.CardCode).Matches(@"^[0-9]{3,4}$").WithMessage("Payment.CardCode.Wrong");
            RuleFor(x => x.ExpireMonth).NotEmpty().WithMessage("Payment.ExpireMonth.Required");
            RuleFor(x => x.ExpireYear).NotEmpty().WithMessage("Payment.ExpireYear.Required");
        }}
}