using System.Collections.Generic;
using System.Web.Mvc;

namespace PPN.API.Plugins.Payments.AuthorizeNet
{
    public class PaymentInfoModel
    {
        public PaymentInfoModel()
        {
            CreditCardTypes = new List<SelectListItem>();
            ExpireMonths = new List<SelectListItem>();
            ExpireYears = new List<SelectListItem>();
        }


        [AllowHtml]
        public string CreditCardType { get; set; }
        public IList<SelectListItem> CreditCardTypes { get; set; }
        [AllowHtml]
        public string CardholderName { get; set; }
        [AllowHtml]
        public string CardNumber { get; set; }
        [AllowHtml]
        public string ExpireMonth { get; set; }
        [AllowHtml]
        public string ExpireYear { get; set; }
        public IList<SelectListItem> ExpireMonths { get; set; }
        public IList<SelectListItem> ExpireYears { get; set; }
        [AllowHtml]
        public string CardCode { get; set; }
    }
}