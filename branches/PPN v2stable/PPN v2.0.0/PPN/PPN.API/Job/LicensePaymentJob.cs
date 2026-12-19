using System.Configuration;
using PPN.API.Helper;
using PPN.API.ViewModelService;
using PPN.Entities.StoredProcedures.Models.License;
using PPN.Service.License;
using Quartz;

namespace PPN.API.Job
{
    [DisallowConcurrentExecution]
    public class OrgLicenseTobeRenewedJob : IJob
    {
        private readonly ILicenseService _licenseService;
        private readonly IAutoPaymentViewModelService _autoPaymentViewModelService;
        public OrgLicenseTobeRenewedJob(ILicenseService licenseService, IAutoPaymentViewModelService autoPaymentViewModelService)
        {
            _licenseService = licenseService;
            _autoPaymentViewModelService = autoPaymentViewModelService;
        }

        public void Execute(IJobExecutionContext context)
        {
            var enableQueuedEmailJob = ConfigurationManager.AppSettings["OrgLicenseTobeRenewedJob"];
            if (enableQueuedEmailJob != "true")
            {
                return;
            }
            var licenseTobeRenewed = _licenseService.OrgLicenseTobeRenewedListGet();
            foreach (var item in licenseTobeRenewed)
            {
                string msgType = string.Empty, msgText = string.Empty;
                var data = _licenseService.OrgLicenseRenewBillSave(item.Id, ref msgType, ref msgText);
                //Send Email Notification to organization
                //TO-DO
                if (msgType == "OK")
                {
                    _autoPaymentViewModelService.OrgLicenseRenewBillNotify(data);
                   
                }
                else
                {
                    LogWriter.WriteLogToFile("OrgLicenseTobeRenewed_Error.txt","Error Id" +item.Id+" MsgText:"+msgText);
                }
            }

        }
    }


    [DisallowConcurrentExecution]
    public class OrgLicenseBillTobePaidJob : IJob
    {

        private readonly ILicenseService _licenseService;
        private readonly IAutoPaymentViewModelService _autoPaymentViewModelService;
        public OrgLicenseBillTobePaidJob(ILicenseService licenseService,IAutoPaymentViewModelService autoPaymentViewModelService)
        {
            _licenseService = licenseService;
            _autoPaymentViewModelService = autoPaymentViewModelService;
        }

        public void Execute(IJobExecutionContext context)
        {
            var enableQueuedEmailJob = ConfigurationManager.AppSettings["OrgLicenseTobePaidJob"];
            if (enableQueuedEmailJob != "true")
            {
                return;
            }
            var licenseTobeRenewed = _licenseService.OrgLicenseBillTobePaidGet();
            foreach (var item in licenseTobeRenewed)
            {
                string msgType = string.Empty, msgText = string.Empty;

                if (item.HasCreditCard)
                {
                    _autoPaymentViewModelService.OrgLicenseRenewBillNotify(null);
                }
                else
                {
                   
                }
                if (msgType == "OK")
                {

                }
                else
                {
                    LogWriter.WriteLogToFile("OrgLicenseTobeRenewed_Error.txt", "Error Id" + item.Id + " MsgText:" + msgText);
                }
            }
        }
    }

   
    [DisallowConcurrentExecution]
    public class PlayerLicenseTobeRenewedGeneratedJob : IJob
    {

        private readonly ILicenseService _licenseService;
        public PlayerLicenseTobeRenewedGeneratedJob(ILicenseService licenseService)
        {
            _licenseService = licenseService;
        }

        public void Execute(IJobExecutionContext context)
        {
            var enableQueuedEmailJob = ConfigurationManager.AppSettings["PlayerLicenseTobeRenewedGeneratedJob"];
            if (enableQueuedEmailJob != "true")
            {
                return;
            }
            var licenseTobeRenewed = _licenseService.PlayerLicenseTobeRenewedListGet();
            foreach (var item in licenseTobeRenewed)
            {
                string msgType = string.Empty, msgText = string.Empty;
                PlayerLicenseRenewBillSaveOutputModel data = _licenseService.PlayerLicenseRenewBillSave(item.PlayerLicenseId, ref msgType, ref msgText);
                //Send Email Notification to organization
                //TO-DO
                if (msgType == "OK")
                {

                }
            }

        }

    }
}