using System.Web.Mvc;

namespace PPN.API.Plugins.Payments.AuthorizeNet
{
    public class ConfigurationModel 
    {
        public int ActiveStoreScopeConfiguration { get; set; }
        public bool UseSandbox { get; set; }
        public int TransactModeId { get; set; }
        public SelectList TransactModeValues { get; set; }
        public string TransactionKey { get; set; }
        public string LoginId { get; set; }
        public decimal AdditionalFee { get; set; }
        public bool AdditionalFeePercentage { get; set; }
    }
}