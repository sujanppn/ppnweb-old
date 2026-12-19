using System;
using System.Collections.Generic;
using System.Web.Http;
using System.Web.Mvc;
using PPN.API.Plugins.Payments.AuthorizeNet;
using PPN.API.Plugins.Payments.AuthorizeNet.Validators;

namespace PPN.API.Controllers.Payment
{
    public class PaymentAuthorizeNetController: ApiController
    {
       
        
      //  [AdminAuthorize]
        [ChildActionOnly]
        public IHttpActionResult Configure()
        {
            //load settings for a chosen store scope
           
           // var authorizeNetPaymentSettings = _settingService.LoadSetting<AuthorizeNetPaymentSettings>(storeScope);

            var model = new ConfigurationModel();
            //model.UseSandbox = authorizeNetPaymentSettings.UseSandbox;
            //model.TransactModeId = Convert.ToInt32(authorizeNetPaymentSettings.TransactMode);
            //model.TransactionKey = authorizeNetPaymentSettings.TransactionKey;
            //model.LoginId = authorizeNetPaymentSettings.LoginId;
            //model.AdditionalFee = authorizeNetPaymentSettings.AdditionalFee;
            //model.AdditionalFeePercentage = authorizeNetPaymentSettings.AdditionalFeePercentage;
            //model.TransactModeValues = authorizeNetPaymentSettings.TransactMode.ToSelectList();

            model.ActiveStoreScopeConfiguration = 0;

            return Ok(model);
        }

        [System.Web.Mvc.HttpPost]
       // [AdminAuthorize]
        [ChildActionOnly]
        public IHttpActionResult Configure(ConfigurationModel model)
        {
            if (!ModelState.IsValid)
                return BadRequest();

            //load settings for a chosen store scope
         //   var storeScope = this.GetActiveStoreScopeConfiguration(_storeService, _workContext);
            var authorizeNetPaymentSettings = new AuthorizeNetPaymentSettings();//_settingService.LoadSetting<AuthorizeNetPaymentSettings>(storeScope);

            //save settings
            authorizeNetPaymentSettings.UseSandbox = model.UseSandbox;
            authorizeNetPaymentSettings.TransactMode = (TransactMode)model.TransactModeId;
            authorizeNetPaymentSettings.TransactionKey = model.TransactionKey;
            authorizeNetPaymentSettings.LoginId = model.LoginId;
            authorizeNetPaymentSettings.AdditionalFee = model.AdditionalFee;
            authorizeNetPaymentSettings.AdditionalFeePercentage = model.AdditionalFeePercentage;
            return Ok(model);
        }

        
        public IHttpActionResult PaymentInfo()
        {
            var model = new PaymentInfoModel();
            
            //CC types
            model.CreditCardTypes.Add(new SelectListItem
                {
                    Text = "Visa",
                    Value = "Visa"
                });
            model.CreditCardTypes.Add(new SelectListItem
            {
                Text = "Master card",
                Value = "MasterCard"
            });
            model.CreditCardTypes.Add(new SelectListItem
            {
                Text = "Discover",
                Value = "Discover"
            });
            model.CreditCardTypes.Add(new SelectListItem
            {
                Text = "Amex",
                Value = "Amex"
            });
            
            //years
            for (int i = 0; i < 15; i++)
            {
                string year = Convert.ToString(DateTime.Now.Year + i);
                model.ExpireYears.Add(new SelectListItem
                {
                    Text = year,
                    Value = year
                });
            }

            //months
            for (int i = 1; i <= 12; i++)
            {
                string text = (i < 10) ? "0" + i : i.ToString();
                model.ExpireMonths.Add(new SelectListItem
                {
                    Text = text,
                    Value = i.ToString()
                });
            }

            return Ok(model);
        }

        [System.Web.Mvc.NonAction]
        public  IList<string> ValidatePaymentForm(FormCollection form)
        {
            var warnings = new List<string>();

            //validate
            var validator = new PaymentInfoValidator();
            var model = new PaymentInfoModel
            {
                CardholderName = form["CardholderName"],
                CardNumber = form["CardNumber"],
                CardCode = form["CardCode"],
                ExpireMonth = form["ExpireMonth"],
                ExpireYear = form["ExpireYear"]
            };
            var validationResult = validator.Validate(model);
            if (!validationResult.IsValid)
                foreach (var error in validationResult.Errors)
                    warnings.Add(error.ErrorMessage);
            return warnings;
        }

       
    }
}