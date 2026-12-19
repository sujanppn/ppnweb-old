using System.Threading;
using System.Threading.Tasks;
using System.Web.Configuration;
using System.Web.Http;
using Microsoft.AspNet.Identity;
using PPN.API.ViewModelService;
using PPN.Service.Notification;
using PPN.Service.Reports;
using Repository.Pattern.UnitOfWork;

namespace PPN.API.Controllers
{
    public class ReportsController : ApiController
    {
        #region scope variable & services
        private readonly IUnitOfWorkAsync _unitOfWorkAsync;
        private readonly CustomUserManager _userManager;
        private readonly INotificationViewModelService _notificationViewModelService;
        private readonly IMessageTemplateService _messageTemplateService;
        private readonly IQueuedEmailService _queuedEmailService;
        private readonly IOrgReportService _orgReportService;
        #endregion

        #region Constructor
        public ReportsController(IUnitOfWorkAsync unitOfWorkAsync, INotificationViewModelService notificationViewModelService,
            IMessageTemplateService messageTemplateService, IQueuedEmailService queuedEmailService, IOrgReportService orgReportService)
        {
            _unitOfWorkAsync = unitOfWorkAsync;
            _notificationViewModelService = notificationViewModelService;
            _messageTemplateService = messageTemplateService;
            _queuedEmailService = queuedEmailService;
            _orgReportService = orgReportService;
            _userManager = Startup.UserManagerFactory();
        }
        #endregion

        [HttpGet]
        [Route("GetOrgPlayersByFilters")]
        public async Task<IHttpActionResult> GetOrgPlayersByFilters()
        {
            var user = _userManager.FindByName(Thread.CurrentPrincipal.Identity.Name);
            var rootURL = WebConfigurationManager.AppSettings["ApiURL"];

            return Ok();
        }
	}
}