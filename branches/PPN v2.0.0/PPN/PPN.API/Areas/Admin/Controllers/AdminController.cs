using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Web.Mvc;
using PPN.API.Areas.Admin.Models;
using PPN.API.Helper;
using PPN.API.ViewModelService;
using PPN.Entities.Models.Coach;
using PPN.Entities.Models.Lookups;
using PPN.Entities.Models.Notification;
using PPN.Entities.Models.Organization;
using PPN.Entities.Models.Partner;
using PPN.Entities.Models.Sports;
using PPN.Entities.Models.User;
using PPN.Entities.StoredProcedures.Models.Org;
using PPN.Entities.StoredProcedures.Models.Reports;
using PPN.Service.Coach;
using PPN.Service.Common;
using PPN.Service.Lookups;
using PPN.Service.Notification;
using PPN.Service.Organization;
using PPN.Service.Partner;
using PPN.Service.Reports;
using PPN.Service.Sports;
using PPN.Service.User;
using Repository.Pattern.UnitOfWork;

namespace PPN.API.Areas.Admin.Controllers
{
    [Authorize(Roles = "Admin, SubAdmin")]
    public class AdminController : Controller
    {
        private readonly IUnitOfWorkAsync _unitOfWorkAsync;
        private readonly IEmailAccountService _emailAccountService;
        private readonly IMessageTemplateService _messageTemplateService;
        private readonly IHitterTypeService _hitterTypeService;
        private readonly ISportsTypeService _sportsTypeService;
        private readonly IPositionService _positionService;
        private readonly IUniformServices _uniformService;
        private readonly IUserQuestionService _userQuestionService;
        private readonly IEditionCategoryService _editionCategoryService;
        private readonly IEthnicityService _ethnicityService;
        private readonly ICoachTitleService _coachTitleService;
        private readonly IPLayerImportService _playerImportService;
        private readonly IOrganizationInfoService _organizationInfoService;
        private readonly IOrgSeasonService _orgSeasonService;
        private readonly ICoachSpecialityService _coachSpecialityService;
        private readonly IOrganizationService _organizationService;
        private readonly ICommonService _commonService;
        private readonly IPartnerService _partnerService;
        private readonly IReportService _reportService;
        private readonly IMobileAppUpdatesModelService _mobileAppUpdateService;


        public AdminController(IUnitOfWorkAsync unitOfWorkAsync, IEmailAccountService emailAccountService, IMessageTemplateService messageTemplateService,
                IHitterTypeService hitterTypeService, ISportsTypeService sportsTypeService, IPositionService positionService, IUniformServices uniformService,
            IUserQuestionService userQuestionService, IEditionCategoryService editionCategoryService, IEthnicityService ethnicityService,
         ICoachTitleService coachTitleService, IPLayerImportService playerImportService, IOrganizationInfoService organizationInfoService,
            IOrgSeasonService orgSeasonService, IMobileAppUpdatesModelService mobileAppUpdatesModelService, IReportService reportService, ICoachSpecialityService coachSpecialityService, IOrganizationService organizationService, ICommonService commonService, IPartnerService partnerService)
        {
            _unitOfWorkAsync = unitOfWorkAsync;
            _emailAccountService = emailAccountService;
            _messageTemplateService = messageTemplateService;
            _hitterTypeService = hitterTypeService;
            _sportsTypeService = sportsTypeService;
            _positionService = positionService;
            _uniformService = uniformService;
            _userQuestionService = userQuestionService;
            _editionCategoryService = editionCategoryService;
            _ethnicityService = ethnicityService;
            _coachTitleService = coachTitleService;
            _playerImportService = playerImportService;
            _organizationInfoService = organizationInfoService;
            _orgSeasonService = orgSeasonService;
            _coachSpecialityService = coachSpecialityService;
            _organizationService = organizationService;
            _commonService = commonService;
            _partnerService = partnerService;
            _mobileAppUpdateService = mobileAppUpdatesModelService;
            _reportService = reportService;


        }

        // GET: /Admin/Home/
        public ActionResult Index()
        {
            return View();
        }

        [Authorize(Roles = "Admin")]
        public ActionResult HelpList()
        {
            return View();
        }

        [Authorize(Roles = "Admin")]
        public ActionResult UpdateHelp()
        {
            return View();
        }

        #region Partner
        [Authorize(Roles = "Admin")]
        public ActionResult PartnerList()
        {
            var data = _partnerService.Query().Select().ToList();
            return View(data);
        }
        [Authorize(Roles = "Admin")]
        public ActionResult AddPartner()
        {
            var data = new Partners();
            return View(data);
        }

        [HttpPost]
        [ValidateInput(false)]
        [Authorize(Roles = "Admin")]
        public ActionResult AddPartner(Partners model)
        {
            //model.Id = 0;
            if (ModelState.IsValid)
            {
                model.CreatedDate = DateTime.UtcNow;
                _partnerService.Insert(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("PartnerList");
            }
            return View(model);
        }

        [Authorize(Roles = "Admin")]
        public ActionResult EditPartner(int id)
        {
            var data = _partnerService.Find(id);
            if (data == null)
                return RedirectToAction("PartnerList");
            return View(data);
        }

        [ValidateInput(false)]
        [HttpPost]
        [Authorize(Roles = "Admin")]
        public ActionResult EditPartner(Partners model)
        {
            if (ModelState.IsValid)
            {
                model.UpdatedDate = DateTime.UtcNow;
                _partnerService.Update(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("PartnerList");
            }
            return View(model);
        }

        [Authorize(Roles = "Admin")]
        public ActionResult DeletePartner(int id)
        {
            var data = _partnerService.Find(id);

            if (data == null)
                return RedirectToAction("PartnerList");
            try
            {
                _partnerService.Delete(data);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("PartnerList");
            }
            catch (Exception ex)
            {
                return RedirectToAction("PartnerList");
            }
        }

        // This is for displaying overall partner report yearly or monthly
        [Authorize(Roles = "Admin")]
        public ActionResult PartnerReportOverall(int? year, int? month)
        {
            ViewBag.IsDownload = "false";

            if (year == null)
                year = DateTime.Now.Year;

            ViewBag.SelectedYear = year;
            ViewBag.SelectedMonth = month ?? 0;
            ViewBag.Year = new SelectList(Enumerable.Range(2016, (DateTime.Now.Year - 2016) + 1).Reverse(), year);

            ViewBag.Month = DateTimeFormatInfo
                       .InvariantInfo
                       .MonthNames
                       .Select((monthName, index) => new SelectListItem
                       {
                           Value = (index + 1).ToString(),
                           Text = monthName,
                           Selected = ((index + 1) == month)
                       });

            var userId = CommonHelper.ReqUserId();
            var model = new PartnerContactedByUserDetails();
            model.Year = year ?? 0;
            model.Month = month ?? 0;
            model.PartnerContactedDetails = _reportService.PartnerContactedReportMonthly(year ?? DateTime.Now.Year, month ?? 0, userId);
            foreach(var item in model.PartnerContactedDetails)
            {
                item.Overall = item.TotalCalls + item.TotalSMS;
            }
            model.PartnerContactedDetails = model.PartnerContactedDetails.OrderByDescending(x => x.Overall).ToList();
            return View(model);
        }

        // Displaying partner report list of any particular partner - with all months
        [Authorize(Roles = "Admin")]
        public ActionResult PartnerReportList(int? partnerId, int? year)
        {
            var partnerInfos = _partnerService.Query(x => x.IsActive).Select(x => new { PartnerId = x.PartnerId, PartnerName = x.PartnerName }).OrderBy(x => x.PartnerName).ToDictionary(x => x.PartnerId, y => y.PartnerName);
            ViewBag.PartnerId = new SelectList(partnerInfos, "Key", "Value", partnerId);
            ViewBag.Year = new SelectList(Enumerable.Range(2020, (DateTime.Now.Year - 2020) + 1).Reverse());
            if (partnerId.HasValue && year.HasValue)
            {
                var startdate = new DateTime(Convert.ToInt32(year), 1, 1);
                var endDate = startdate.AddYears(1).AddDays(-1);
                //var data = _reportService.PartnerMonthwiseReport(1, Convert.ToInt32(partnerId), startdate, endDate);
                //return View(data);
                return View();

            }
            return View();
        }


        // Displaying particular partner contacted report for year or month
        [Authorize(Roles = "Admin")]
        public ActionResult PartnerReportByPartner(int partnerId, int year, int month)
        {
            //var organizationInfos = _organizationInfoService.GetAllOrganizationDdl();
            //ViewBag.OrganizationId = new SelectList(organizationInfos, "Key", "Value", orgId);
            //ViewBag.OrgTitle = organizationInfos.FirstOrDefault(x => x.Key == orgId).Value;

            //var startdate = new DateTime(year, month, 1);
            //var endDate = startdate.AddMonths(1).AddDays(-1);
            //var input = new OrgPaymentAmount_GetInput
            //{
            //    OrganizationId = orgId,
            //    StartDate = startdate,
            //    EndDate = endDate,
            //    ShowAll = true
            //};
           // var data = _organizationService.GetPPNtoOrgPaymentList(input);
            return View();
        }


        #endregion

        #region Mobile App Updates
        [Authorize(Roles = "Admin")]
        public ActionResult MobileAppUpdatesList()
        {
            var data = _mobileAppUpdateService.Query().Select().ToList().OrderByDescending(x=> x.PublishedDate);
            return View(data);
        }
        [Authorize(Roles = "Admin")]
        public ActionResult AddMobileAppUpdates()
        {
            var data = new MobileAppUpdatesModel();
            return View(data);
        }

        [HttpPost]
        [ValidateInput(false)]
        [Authorize(Roles = "Admin")]
        public ActionResult AddMobileAppUpdates(MobileAppUpdatesModel model)
        {
            //model.Id = 0;
            if (ModelState.IsValid)
            {
                _mobileAppUpdateService.Insert(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("MobileAppUpdatesList");
            }
            return View(model);
        }

        [Authorize(Roles = "Admin")]
        public ActionResult EditMobileAppUpdates(int id)
        {
            var data = _mobileAppUpdateService.Find(id);
            if (data == null)
                return RedirectToAction("MobileAppUpdatesList");
            return View(data);
        }

        [ValidateInput(false)]
        [HttpPost]
        [Authorize(Roles = "Admin")]
        public ActionResult EditMobileAppUpdates(MobileAppUpdatesModel model)
        {
            if (ModelState.IsValid)
            {
                _mobileAppUpdateService.Update(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("MobileAppUpdatesList");
            }
            return View(model);
        }

        [Authorize(Roles = "Admin")]
        public ActionResult DeleteMobileAppUpdates(int id)
        {
            var data = _mobileAppUpdateService.Find(id);

            if (data == null)
                return RedirectToAction("MobileAppUpdatesList");
            try
            {
                _mobileAppUpdateService.Delete(data);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("MobileAppUpdatesList");
            }
            catch (Exception ex)
            {
                return RedirectToAction("MobileAppUpdatesList");
            }
        }
        #endregion

        #region EmailAccount
        [Authorize(Roles = "Admin")]
        public ActionResult EmailAccountList()
        {
            var data = _emailAccountService.Queryable().ToList();
            return View(data);
        }
        [Authorize(Roles = "Admin")]
        public ActionResult AddEmailAccount()
        {
            var data = new EmailAccount();
            return View(data);
        }

        [HttpPost]
        [Authorize(Roles = "Admin")]
        public ActionResult AddEmailAccount(EmailAccount model)
        {
            //model.Id = 0;
            if (ModelState.IsValid)
            {
                _emailAccountService.Insert(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("EmailAccountList");
            }
            return View(model);
        }

        [Authorize(Roles = "Admin")]
        public ActionResult EditEmailAccount(int id)
        {
            var data = _emailAccountService.Find(id);
            if (data == null)
                return RedirectToAction("EmailAccountList");
            return View(data);
        }

        [HttpPost]
        [Authorize(Roles = "Admin")]
        public ActionResult EditEmailAccount(EmailAccount model)
        {
            if (ModelState.IsValid)
            {
                _emailAccountService.Update(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("EmailAccountList");
            }
            return View(model);
        }

        [Authorize(Roles = "Admin")]
        public ActionResult DeleteEmailAccount(int id)
        {
            var data = _emailAccountService.Find(id);

            if (data == null)
                return RedirectToAction("EmailAccountList");
            try
            {
                _emailAccountService.Delete(data);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("EmailAccountList");
            }
            catch (Exception ex)
            {
                return RedirectToAction("EmailAccountList");
                //ModelState.AddModelError("", "Account in use. Can't delete");
            }
            return View(data);
        }
        #endregion

        #region EmailTemplate
        [Authorize(Roles = "Admin")]
        public ActionResult MessageTemplateList()
        {
            var data = _messageTemplateService.Query().Include(x => x.EmailAccount).Select().ToList();
            return View(data);
        }
        [Authorize(Roles = "Admin")]
        public ActionResult AddMessageTemplate()
        {
            var data = new MessageTemplate();

            var emaillist = _emailAccountService.Queryable().ToDictionary(x => x.Id, y => y.DisplayName);
            //var emailAccountDdl = new SelectList(emaillist);
            ViewBag.EmailAccountList = emaillist;
            return View(data);
        }

        [HttpPost]
        [ValidateInput(false)]
        [Authorize(Roles = "Admin")]
        public ActionResult AddMessageTemplate(MessageTemplate model)
        {
            //model.Id = 0;
            if (ModelState.IsValid)
            {
                _messageTemplateService.Insert(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("MessageTemplateList");
            }
            return View(model);
        }

        [Authorize(Roles = "Admin")]
        public ActionResult EditMessageTemplate(int id)
        {
            var data = _messageTemplateService.Find(id);
            if (data == null)
                return RedirectToAction("MessageTemplateList");
            var emaillist = _emailAccountService.Queryable().ToDictionary(x => x.Id, y => y.DisplayName);
            ViewBag.EmailAccountList = emaillist;
            return View(data);
        }
        [ValidateInput(false)]
        [HttpPost]
        [Authorize(Roles = "Admin")]
        public ActionResult EditMessageTemplate(MessageTemplate model)
        {
            if (ModelState.IsValid)
            {
                _messageTemplateService.Update(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("MessageTemplateList");
            }
            return View(model);
        }

        [Authorize(Roles = "Admin")]
        public ActionResult DeleteMessageTemplate(int id)
        {
            var data = _messageTemplateService.Find(id);

            if (data == null)
                return RedirectToAction("MessageTemplateList");
            try
            {
                _messageTemplateService.Delete(data);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("MessageTemplateList");
            }
            catch (Exception ex)
            {
                return RedirectToAction("MessageTemplateList");
                //ModelState.AddModelError("", "Account in use. Can't delete");
            }
            return View(data);
        }
        #endregion

        #region HitterType
        [Authorize(Roles = "Admin")]
        public ActionResult HitterTypeList()
        {
            var data = _hitterTypeService.Queryable().ToList();
            return View(data);
        }
        [Authorize(Roles = "Admin")]
        public ActionResult AddHitterType()
        {
            var data = new HitterType();
            return View(data);
        }

        [HttpPost]
        [Authorize(Roles = "Admin")]
        public ActionResult AddHitterType(HitterType model)
        {
            //model.Id = 0;
            if (ModelState.IsValid)
            {
                _hitterTypeService.Insert(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("HitterTypeList");
            }
            return View(model);
        }

        [Authorize(Roles = "Admin")]
        public ActionResult EditHitterType(int id)
        {
            var data = _hitterTypeService.Find(id);
            if (data == null)
                return RedirectToAction("HitterTypeList");
            return View(data);
        }

        [HttpPost]
        [Authorize(Roles = "Admin")]
        public ActionResult EditHitterType(HitterType model)
        {
            if (ModelState.IsValid)
            {
                _hitterTypeService.Update(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("HitterTypeList");
            }
            return View(model);
        }

        [Authorize(Roles = "Admin")]
        public ActionResult DeleteHitterType(int id)
        {
            var data = _hitterTypeService.Find(id);

            if (data == null)
                return RedirectToAction("HitterTypeList");
            try
            {
                _hitterTypeService.Delete(data);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("HitterTypeList");
            }
            catch (Exception ex)
            {
                return RedirectToAction("HitterTypeList");
                //ModelState.AddModelError("", "Account in use. Can't delete");
            }
            return View(data);
        }
        #endregion

        #region SportsPositionOld
        //public ActionResult SportsPositionList()
        //{
        //    var data = _sportsPositionService.Query().Include(x => x.SportsType).Include(x => x.Position).Select().ToList();
        //    return View(data);
        //}
        //public ActionResult AddSportsPosition()
        //{
        //    var data = new SportsPosition();

        //    var emaillist = _emailAccountService.Queryable().ToDictionary(x => x.Id, y => y.DisplayName);
        //    //var emailAccountDdl = new SelectList(emaillist);
        //    ViewBag.EmailAccountList = emaillist;
        //    return View(data);
        //}

        //[HttpPost]
        //[ValidateInput(false)]
        //public ActionResult AddSportsPosition(SportsPosition model)
        //{
        //    //model.Id = 0;
        //    if (ModelState.IsValid)
        //    {
        //        _sportsPositionService.Insert(model);
        //        _unitOfWorkAsync.SaveChanges();
        //        return RedirectToAction("SportsPositionList");
        //    }
        //    return View(model);
        //}

        //public ActionResult EditSportsPosition(int id)
        //{
        //    var data = _sportsPositionService.Find(id);
        //    if (data == null)
        //        return RedirectToAction("SportsPositionList");
        //    var emaillist = _emailAccountService.Queryable().ToDictionary(x => x.Id, y => y.DisplayName);
        //    ViewBag.EmailAccountList = emaillist;
        //    return View(data);
        //}

        //[HttpPost]
        //[ValidateInput(false)]
        //public ActionResult EditSportsPosition(SportsPosition model)
        //{
        //    if (ModelState.IsValid)
        //    {
        //        _sportsPositionService.Update(model);
        //        _unitOfWorkAsync.SaveChanges();
        //        return RedirectToAction("SportsPositionList");
        //    }
        //    return View(model);
        //}

        //public ActionResult DeleteSportsPosition(int id)
        //{
        //    var data = _sportsPositionService.Find(id);

        //    if (data == null)
        //        return RedirectToAction("SportsPositionList");
        //    try
        //    {
        //        _sportsPositionService.Delete(data);
        //        _unitOfWorkAsync.SaveChanges();
        //        return RedirectToAction("SportsPositionList");
        //    }
        //    catch (Exception ex)
        //    {
        //        return RedirectToAction("SportsPositionList");
        //        //ModelState.AddModelError("", "Account in use. Can't delete");
        //    }
        //    return View(data);
        //}
        #endregion

        #region Sports

        [Authorize(Roles = "Admin")]
        public ActionResult SportsTypeList()
        {
            // var data = _hitterTypeService.Queryable().ToList();
            var data = _sportsTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();
            return View(data);
        }

        [Authorize(Roles = "Admin")]
        public ActionResult AddSportType()
        {
            var data = new SportsType();
            return View(data);
        }


        [HttpPost]
        [Authorize(Roles = "Admin")]
        public ActionResult AddSportType(SportsType model)
        {
            model.DefSportsId = model.DefSportsId.ToLower();
            //model.Id = 0;
            if (ModelState.IsValid)
            {
                _sportsTypeService.Insert(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("SportsTypeList");
            }
            return View(model);
        }

        [Authorize(Roles = "Admin")]
        public ActionResult EditSportType(int id = 0)
        {
            var data = _sportsTypeService.Find(id);
            if (data == null)
                return RedirectToAction("SportsTypeList");
            return View(data);
        }

        [HttpPost]
        [Authorize(Roles = "Admin")]
        public ActionResult EditSportType(SportsType model)
        {
            model.DefSportsId = model.DefSportsId.ToLower();
            if (ModelState.IsValid)
            {
                _sportsTypeService.Update(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("SportsTypeList");
            }
            return View(model);
        }

        [Authorize(Roles = "Admin")]
        public ActionResult DeleteSportType(int id)
        {
            var data = _sportsTypeService.Find(id);

            if (data == null)
                return RedirectToAction("SportsTypeList");
            try
            {
                data.DeletedDate = DateTime.UtcNow;

                _sportsTypeService.Update(data);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("SportsTypeList");
            }
            catch (Exception ex)
            {
                return RedirectToAction("SportsTypeList");

            }
            return View(data);
        }
        #endregion

        #region SportsPosition

        [Authorize(Roles = "Admin")]
        public ActionResult SportsPositionList(int? id)
        {
            if (id == null)
                id = 0;
            IEnumerable<SportsType> sportsTypes = _sportsTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();
            ViewBag.SportsId = new SelectList(sportsTypes, "SportsId", "SportsName", id);
            var data = _positionService.Query().Include(x => x.SportsType).Select().Where(x => x.DeletedDate == null && x.SportsId == id).ToList();
            return View("SportsPositionList", data);

            return View(data);
        }


        [Authorize(Roles = "Admin")]
        public ActionResult AddSportsPosition()
        {

            IEnumerable<SportsType> sportsTypes = _sportsTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();
            ViewBag.SportsId = new SelectList(sportsTypes, "SportsId", "SportsName");
            var data = new Position();
            return View(data);
        }


        [HttpPost]
        [Authorize(Roles = "Admin")]
        public ActionResult AddSportsPosition(Position model)
        {

            IEnumerable<SportsType> sportsTypes = _sportsTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();
            ViewBag.SportsId = new SelectList(sportsTypes, "SportsId", "SportsName", model.SportsId);

            var duplicateData = _positionService.Queryable()
               .Where(x => x.SportsId == model.SportsId
                   && x.ShortName == model.ShortName
                   && x.PositionName == model.PositionName
                   && x.DeletedDate == null).Count();

            if (duplicateData > 0)
            {
                ViewBag.AlertMessage = "Same postion cannot be added more than once";
                return View("AddSportsPosition", model);
            }

            if (ModelState.IsValid)
            {
                _positionService.Insert(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("SportsPositionList", new { id = model.SportsId });
            }


            return View(model);
        }

        [Authorize(Roles = "Admin")]
        public ActionResult EditSportsPosition(int id = 0)
        {
            IEnumerable<SportsType> sportsTypes = _sportsTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();
            var data = _positionService.Find(id);
            if (data == null)
                return RedirectToAction("SportsPositionList");

            ViewBag.SportsId = new SelectList(sportsTypes, "SportsId", "SportsName", data.SportsId);
            return View(data);
        }

        [HttpPost]
        [Authorize(Roles = "Admin")]
        public ActionResult EditSportsPosition(Position model)
        {
            IEnumerable<SportsType> sportsTypes = _sportsTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();


            var duplicateData = _positionService.Queryable()
               .Where(x => x.PositionId != model.PositionId
                   && x.SportsId == model.SportsId
                   && x.ShortName == model.ShortName
                   && x.PositionName == model.PositionName
                   && x.DeletedDate == null).Count();
            ViewBag.SportsId = new SelectList(sportsTypes, "SportsId", "SportsName", model.SportsId);

            if (duplicateData > 0)
            {
                TempData["AlertMessage"] = "Same positon cannot be edited";
                return RedirectToAction("EditSportsPosition", model.PositionId);
            }

            if (ModelState.IsValid)
            {
                _positionService.Update(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("SportsPositionList", new { id = model.SportsId });
            }

            return View(model);
        }

        [Authorize(Roles = "Admin")]
        public ActionResult DeleteSportsPosition(int id)
        {
            var data = _positionService.Find(id);

            if (data == null)
                return RedirectToAction("SportsPositionList");
            try
            {
                _positionService.Delete(data);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("SportsPositionList");
            }
            catch (Exception ex)
            {
                return RedirectToAction("SportsPositionList");
                //ModelState.AddModelError("", "Account in use. Can't delete");
            }
            return View(data);
        }

        #endregion

        #region Uniforms

        [Authorize(Roles = "Admin")]
        public ActionResult UniformsList()
        {
            var data = _uniformService.Query().Include(x => x.SportsType).Select().Where(x => x.DeletedDate == null).ToList();
            return View(data);
        }

        [Authorize(Roles = "Admin")]
        public ActionResult AddUniforms()
        {

            IEnumerable<SportsType> sportsTypes = _sportsTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();
            ViewBag.SportsId = new SelectList(sportsTypes, "SportsId", "SportsName");
            var data = new Uniforms();
            return View(data);
        }


        [HttpPost]
        public ActionResult AddUniforms(Uniforms model)
        {

            IEnumerable<SportsType> sportsTypes = _sportsTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();
            model.CreatedDate = DateTime.UtcNow;
            if (ModelState.IsValid)
            {
                _uniformService.Insert(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("UniformsList");
            }

            ViewBag.SportsId = new SelectList(sportsTypes, "SportsId", "SportsName", model.SportsId);
            return View(model);
        }

        [Authorize(Roles = "Admin")]
        public ActionResult EditUniforms(int id = 0)
        {
            IEnumerable<SportsType> sportsTypes = _sportsTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();
            var data = _uniformService.Find(id);
            if (data == null)
                return RedirectToAction("UniformsList");

            ViewBag.SportsId = new SelectList(sportsTypes, "SportsId", "SportsName", data.SportsId);
            return View(data);
        }

        [HttpPost]
        [Authorize(Roles = "Admin")]
        public ActionResult EditUniforms(Uniforms model)
        {
            IEnumerable<SportsType> sportsTypes = _sportsTypeService.Queryable().Where(x => x.DeletedDate == null).ToList();

            model.UpdatedDate = DateTime.UtcNow;

            if (ModelState.IsValid)
            {
                _uniformService.Update(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("UniformsList");
            }

            ViewBag.SportsId = new SelectList(sportsTypes, "SportsId", "SportsName", model.SportsId);

            return View(model);
        }

        [Authorize(Roles = "Admin")]
        public ActionResult DeleteUniforms(int id)
        {
            var data = _uniformService.Find(id);

            if (data == null)
                return RedirectToAction("UniformsList");
            try
            {
                _uniformService.Delete(data);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("UniformsList");
            }
            catch (Exception ex)
            {
                return RedirectToAction("UniformsList");
                //ModelState.AddModelError("", "Account in use. Can't delete");
            }
            return View(data);
        }

        #endregion

        #region UserQuestion

        [Authorize(Roles = "Admin")]
        public ActionResult UserQuestionsList()
        {
            var data = _userQuestionService.Query().Include(x => x.EditionCategory).Select().Where(x => x.DeletedDate == null).ToList();
            return View(data);
        }

        [Authorize(Roles = "Admin")]
        public ActionResult AddUserQuestion()
        {

            IEnumerable<EditionCategory> editionCategories = _editionCategoryService.Queryable().Where(x => x.DeletedDate == null).ToList();
            ViewBag.EditionCategoryId = new SelectList(editionCategories, "EditionCategoryId", "EditionCategoryName");
            var data = new UserQuestion();
            return View(data);
        }


        [HttpPost]
        [Authorize(Roles = "Admin")]
        public ActionResult AddUserQuestion(UserQuestion model)
        {
            IEnumerable<EditionCategory> editionCategories = _editionCategoryService.Queryable().Where(x => x.DeletedDate == null).ToList();
            model.CreatedDate = DateTime.UtcNow;

            if (ModelState.IsValid)
            {
                _userQuestionService.Insert(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("UserQuestionsList");
            }

            ViewBag.EditionCategoryId = new SelectList(editionCategories, "EditionCategoryId", "EditionCategoryName", model.EditionCategoryId);
            return View(model);
        }

        [Authorize(Roles = "Admin")]
        public ActionResult EditUserQuestion(int id = 0)
        {
            IEnumerable<EditionCategory> editionCategories = _editionCategoryService.Queryable().Where(x => x.DeletedDate == null).ToList();
            var data = _userQuestionService.Find(id);
            if (data == null)
                return RedirectToAction("UserQuestionsList");

            ViewBag.EditionCategoryId = new SelectList(editionCategories, "EditionCategoryId", "EditionCategoryName", data.EditionCategoryId);
            return View(data);
        }

        [HttpPost]
        [Authorize(Roles = "Admin")]
        public ActionResult EditUserQuestion(UserQuestion model)
        {
            IEnumerable<EditionCategory> editionCategories = _editionCategoryService.Queryable().Where(x => x.DeletedDate == null).ToList();


            model.UpdatedDate = DateTime.UtcNow;

            if (ModelState.IsValid)
            {
                _userQuestionService.Update(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("UserQuestionsList");
            }

            ViewBag.SportsId = new SelectList(editionCategories, "EditionCategoryId", "EditionCategoryName", model.EditionCategoryId);

            return View(model);
        }

        [Authorize(Roles = "Admin")]
        public ActionResult DeleteUserQuestion(int id)
        {
            var data = _userQuestionService.Find(id);

            if (data == null)
                return RedirectToAction("UserQuestionsList");
            try
            {
                _userQuestionService.Delete(data);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("UserQuestionsList");
            }
            catch (Exception ex)
            {
                return RedirectToAction("UserQuestionsList");
                //ModelState.AddModelError("", "Account in use. Can't delete");
            }
            return View(data);
        }

        #endregion

        #region ethnicity
        [Authorize(Roles = "Admin")]
        public ActionResult EthnicityList()
        {
            var data = _ethnicityService.Queryable().Where(x => x.DeletedDate == null).ToList();
            return View(data);
        }

        [Authorize(Roles = "Admin")]
        public ActionResult AddEthnicity()
        {

            var data = new Ethnicity();
            return View(data);
        }


        [HttpPost]
        [Authorize(Roles = "Admin")]
        public ActionResult AddEthnicity(Ethnicity model)
        {
            if (ModelState.IsValid)
            {
                model.CreatedDate = DateTime.UtcNow;
                _ethnicityService.Insert(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("EthnicityList");
            }

            return View(model);
        }

        [Authorize(Roles = "Admin")]
        public ActionResult EditEthnicity(int id = 0)
        {
            var data = _ethnicityService.Find(id);
            if (data == null)
                return RedirectToAction("EthnicityList");

            return View(data);
        }

        [HttpPost]
        [Authorize(Roles = "Admin")]
        public ActionResult EditEthnicity(Ethnicity model)
        {
            model.UpdatedDate = DateTime.UtcNow;
            if (ModelState.IsValid)
            {
                _ethnicityService.Update(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("EthnicityList");
            }

            return View(model);
        }

        [Authorize(Roles = "Admin")]
        public ActionResult DeleteEthnicity(int id)
        {
            var data = _ethnicityService.Find(id);

            if (data == null)
                return RedirectToAction("EthnicityList");
            try
            {
                data.DeletedDate = DateTime.UtcNow;
                _ethnicityService.Update(data);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("EthnicityList");
            }
            catch (Exception ex)
            {
                return RedirectToAction("EthnicityList");
                //ModelState.AddModelError("", "Account in use. Can't delete");
            }
            return View(data);
        }
        #endregion

        #region CoachTitle
        [Authorize(Roles = "Admin")]
        public ActionResult CoachTitleList()
        {
            var data = _coachTitleService.Queryable().Where(x => x.DeletedDate == null).ToList();
            return View(data);
        }

        [Authorize(Roles = "Admin")]
        public ActionResult AddCoachTitle()
        {

            var data = new CoachTitleModel();
            return View(data);
        }


        [HttpPost]
        [Authorize(Roles = "Admin")]
        public ActionResult AddCoachTitle(CoachTitleModel model)
        {
            if (ModelState.IsValid)
            {
                model.CreatedDate = DateTime.UtcNow;
                _coachTitleService.Insert(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("CoachTitleList");
            }

            return View(model);
        }

        [Authorize(Roles = "Admin")]
        public ActionResult EditCoachTitle(int id = 0)
        {
            var data = _coachTitleService.Find(id);
            if (data == null)
                return RedirectToAction("CoachTitleList");

            return View(data);
        }

        [HttpPost]
        [Authorize(Roles = "Admin")]
        public ActionResult EditCoachTitle(CoachTitleModel model)
        {
            model.UpdatedDate = DateTime.UtcNow;
            if (ModelState.IsValid)
            {
                _coachTitleService.Update(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("CoachTitleList");
            }

            return View(model);
        }

        [Authorize(Roles = "Admin")]
        public ActionResult DeleteCoachTitle(int id)
        {
            var data = _coachTitleService.Find(id);

            if (data == null)
                return RedirectToAction("CoachTitleList");
            try
            {
                data.DeletedDate = DateTime.UtcNow;
                _coachTitleService.Update(data);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("CoachTitleList");
            }
            catch (Exception ex)
            {
                return RedirectToAction("CoachTitleList");
            }
            return View(data);
        }
        #endregion


        #region CoachSpeciality


        [Authorize(Roles = "Admin")]
        public ActionResult CoachSpecialityList()
        {


            var data = _coachSpecialityService.Query().Include(x => x.SportsType).Select().Where(x => x.DeletedDate == null).ToList();
            return View(data);
        }

        [Authorize(Roles = "Admin")]
        public ActionResult CoachSpecialityAdd()
        {

            var data = new CoachSpeciality();
            return View(data);
        }


        [HttpPost]
        [Authorize(Roles = "Admin")]
        public ActionResult CoachSpecialityAdd(CoachSpeciality model)
        {
            if (ModelState.IsValid)
            {
                model.CreatedDate = DateTime.UtcNow;
                _coachSpecialityService.Insert(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("CoachSpecialityList");
            }

            return View(model);
        }

        [Authorize(Roles = "Admin")]
        public ActionResult CoachSpecialityEdit(int id = 0)
        {
            var data = _coachSpecialityService.Find(id);
            if (data == null)
                return RedirectToAction("CoachSpecialityList");

            return View(data);
        }

        [HttpPost]
        [Authorize(Roles = "Admin")]
        public ActionResult CoachSpecialityEdit(CoachSpeciality model)
        {
            model.UpdatedDate = DateTime.UtcNow;
            if (ModelState.IsValid)
            {
                _coachSpecialityService.Update(model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("CoachSpecialityList");
            }

            return View(model);
        }

        [Authorize(Roles = "Admin")]
        public ActionResult CoachSpecialityDelete(int id)
        {
            var data = _coachSpecialityService.Find(id);

            if (data == null)
                return RedirectToAction("CoachSpecialityList");
            try
            {
                data.DeletedDate = DateTime.UtcNow;
                _coachSpecialityService.Update(data);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("CoachSpecialityList");
            }
            catch (Exception ex)
            {
                return RedirectToAction("CoachSpecialityList");
            }
            return View(data);
        }
        #endregion
        #region ImportPlayer
        [Authorize(Roles = "Admin")]
        public ActionResult ImportPlayerList(int? importNumber)
        {
            //var data = _playerImportService.Query().Select().ToList();

            var data = _playerImportService.Query().Select().Where(x => x.ImportedFlag == false || x.ImportedFlag == null).ToList();
            var ImportNumbers = data.Select(x => x.ImportNumber).Distinct().ToList();
            ViewBag.ImportNumber = new SelectList(ImportNumbers);
            if (importNumber != null)
            {
                //var data = _playerImportService.Queryable().Where(x => x.ImportNumber == importNumber && x.OrganizationId == organizationId);
                data = data.Where(x => x.ImportNumber == importNumber).ToList();
            }
            return View(data);
        }

        [Authorize(Roles = "Admin")]
        public ActionResult InsertImportedPlayerList()
        {

            var data = new InsertImportedPlayerFinal();
            IEnumerable<OrganizationInfo> organizationInfos = _organizationInfoService.Query().Select().Where(x => x.DeletedDate == null);
            ViewBag.OrganizationId = new SelectList(organizationInfos, "OrganizationId", "OrganizationName");
            ViewBag.SeasonId = new SelectList("SeasonId", "SeasonName");
            List<ImportErrorLog> temp = new List<ImportErrorLog>();
            data.importErrorLogList = temp;
            return View(data);
        }
        [HttpPost]
        public ActionResult InsertImportedPlayerList(InsertImportedPlayerFinal model)
        {
            IEnumerable<OrganizationInfo> organizationInfos = _organizationInfoService.Query().Select().Where(x => x.DeletedDate == null);
            ViewBag.OrganizationId = new SelectList(organizationInfos, "OrganizationId", "OrganizationName", model.OrganizationId);
            var SeasonList = _orgSeasonService.Queryable().Where(x => x.OrganizationId == model.OrganizationId && x.DeletedDate == null && x.SeasonEndDate >= DateTime.UtcNow).ToList();
            ViewBag.SeasonId = new SelectList(SeasonList, "SeasonId", "SeasonName", model.SeasonId);
            if (model.OrganizationId != null && model.OrganizationId > 0 && model.ImportNumber > 0)
            {
                if (model.PlayerImport)
                {
                    PlayerImportInputModel playerImportInputModel = new PlayerImportInputModel();
                    playerImportInputModel.ImportNumber = model.ImportNumber;
                    playerImportInputModel.OrganizationId = model.OrganizationId;
                    playerImportInputModel.SeasonId = model.SeasonId;
                    var data = _playerImportService.InsertPlayerList(playerImportInputModel);
                    model.importErrorLogList = data;
                    ViewBag.ErrorCount = data.Count();
                }
                else if (model.CoachImport)
                {
                    CoachImportInputModel coachImportInputModel = new CoachImportInputModel();
                    coachImportInputModel.ImportNumber = model.ImportNumber;
                    coachImportInputModel.OrganizationId = model.OrganizationId;
                    var data = _playerImportService.InsertCoachList(coachImportInputModel);
                    model.importErrorLogList = data;
                    ViewBag.ErrorCount = data.Count();
                }
                else
                {
                    ViewBag.MessageForChecking = "PLease select CoachImport Or playerImport before submitting";
                    model.importErrorLogList = new List<ImportErrorLog>();
                }
                ViewBag.Message = "post";
                return View(model);
            }
            model.importErrorLogList = new List<ImportErrorLog>();
            return View(model);
        }

        [Authorize(Roles = "Admin")]
        public ActionResult EditImportedPlayer(int serialNumber, int importNumber)
        {
            //to get the unqiue data with serialNumber and importnumber
            var data = _playerImportService.Find(serialNumber, importNumber);
            if (data == null)
            {
                return RedirectToAction("ImportPlayerList");
            }

            return View(data);
        }

        [HttpPost]
        public ActionResult EditImportedPlayer(PlayerImport Model)
        {

            if (ModelState.IsValid)
            {
                _playerImportService.Update(Model);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("ImportPlayerList");
            }

            return View(Model);
        }

        [Authorize(Roles = "Admin")]
        public ActionResult DeleteImportedPlayer(int serialNumber, int importNumber)
        {

            var data = _playerImportService.Find(serialNumber, importNumber);

            if (data == null)
                return RedirectToAction("ImportPlayerList");
            try
            {
                //data.DeletedDate = DateTime.UtcNow;
                _playerImportService.Delete(data);
                _unitOfWorkAsync.SaveChanges();
                return RedirectToAction("ImportPlayerList");
            }
            catch (Exception ex)
            {
                return RedirectToAction("ImportPlayerList");
            }
        }
        [Authorize(Roles = "Admin")]
        public JsonResult GetSeasonId(int organizationId)
        {
            var data = _orgSeasonService.Queryable().Where(x => x.OrganizationId == organizationId && x.DeletedDate == null && x.SeasonEndDate >= DateTime.UtcNow).ToList();
            return Json(data, JsonRequestBehavior.AllowGet);
        }
        #endregion

        #region PPNTransactionFee

        [Authorize(Roles = "Admin")]
        public ActionResult PPNTransactionFeeList(int? orgId)
        {
            //var organizationInfos = _organizationInfoService.Query().Select().Where(x => x.DeletedDate == null);
            //ViewBag.OrganizationId = new SelectList(organizationInfos, "OrganizationId", "OrganizationName", orgId);
            var organizationInfos = _organizationInfoService.GetAllOrganizationDdl();
            ViewBag.OrganizationId = new SelectList(organizationInfos, "Key", "Value", orgId);
            var data = _organizationService.GetPPNTransactionFee(orgId, null);
            return View(data);
        }

        [Authorize(Roles = "Admin")]
        public ActionResult EditPPNTransactionFee(int? id, int? orgId)
        {
            // In progress
            PPNTransctionFeeModel data = _organizationService.GetPPNTransactionFee(null, id).FirstOrDefault(x => x.PPNTransactionFeeId == id);
            if (data == null)
                return RedirectToAction("PPNTransactionFeeList");

            var output = new PPNTransactionFeeViewModel
            {
                PPNTransactionFeeId = data.PPNTransactionFeeId,
                UpToCost = data.UptoCost,
                TransactionFee = data.TransactionFee,
                OrgCommissionPercent = data.OrgCommissionPercent
            };
            return View(output);
        }

        [HttpPost]
        [Authorize(Roles = "Admin")]
        public ActionResult EditPPNTransactionFee(PPNTransactionFeeViewModel model)
        {
            var input = new PPNTransactionFee_UpdateInput();
            if (ModelState.IsValid)
            {

                input.ActionType = "UPDATE";
                input.PPNTransactionFeeId = model.PPNTransactionFeeId;
                input.TransactionFee = model.TransactionFee;
                input.UpToCost = model.UpToCost;
                input.OrgCommissionPercent = model.OrgCommissionPercent;
                _organizationService.SavePPNTransactionFee(input);
            }
            if (input.MsgType == "OK")
            {
                return RedirectToAction("PPNTransactionFeeList");
            }
            ViewBag.Message = input.MsgText;
            return View(model);
        }

        [Authorize(Roles = "Admin")]
        public ActionResult AddPPNTransactionFee()
        {
            return View();
        }

        [HttpPost]
        [Authorize(Roles = "Admin")]
        public ActionResult AddPPNTransactionFee(PPNTransactionFeeViewModel model)
        {
            var input = new PPNTransactionFee_UpdateInput();
            if (ModelState.IsValid)
            {
                input.ActionType = "ADD";
                input.PPNTransactionFeeId = model.PPNTransactionFeeId;
                input.TransactionFee = model.TransactionFee;
                input.UpToCost = model.UpToCost;
                input.OrgCommissionPercent = model.OrgCommissionPercent;
                _organizationService.SavePPNTransactionFee(input);
            }
            if (input.MsgType == "OK")
            {
                return RedirectToAction("PPNTransactionFeeList");
            }
            ViewBag.Message = input.MsgText;
            return View(model);
        }

        [HttpPost]
        [Authorize(Roles = "Admin")]
        public ActionResult PPNTranOrgCommissionUpdate(PPNTranOrgCommissionUpdateViewModel model)
        {
            var input = new PPNTranOrgCommissionUpdateInput();
            if (ModelState.IsValid)
            {
                input.PPNTransactionFeeId = model.PPNTransactionFeeId;
                input.OrgCommissionPercent = model.OrgCommissionPercent;
                input.OrganizationId = model.OrganizationId;
                input.PPNTranOrgCommissionId = model.PPNTranOrgCommissionId;
                _organizationService.SavePPNTranOrgCommission(input);
            }
            if (input.MsgType == "OK")
            {
                return RedirectToAction("PPNTransactionFeeList", new { orgId = model.OrganizationId });
            }
            ViewBag.Message = input.MsgText;
            return RedirectToAction("PPNTransactionFeeList");
        }

        [Authorize(Roles = "Admin")]
        public ActionResult DeleteTransactionFee(int Id)
        {
            var model = new PPNTransactionFee_UpdateInput
            {
                ActionType = "DELETE",
                PPNTransactionFeeId = Id
            };
            _organizationService.SavePPNTransactionFee(model);
            if (model.MsgType == "OK")
            {
                return RedirectToAction("PPNTransactionFeeList");
            }
            TempData["Message"] = model.MsgText;
            return RedirectToAction("PPNTransactionFeeList");
        }

        [Authorize(Roles = "Admin")]
        public ActionResult GetEventCollectedAmountList(int? orgId, DateTime? StartDate, DateTime? EndDate, string TimeZoneIdentifier)
        {

            IEnumerable<OrganizationInfo> organizationInfos = _organizationInfoService.Query().Select().Where(x => x.DeletedDate == null);
            ViewBag.OrganizationId = new SelectList(organizationInfos, "OrganizationId", "OrganizationName", orgId);
            if (StartDate == null || EndDate == null || orgId == null)
            {
                var output = new List<EventAmountCollectedModel>();
                return View(output);
            }

            var data = _organizationService.GetEventCollectedAmountList(orgId, StartDate, EndDate, TimeZoneIdentifier);
            return View(data);
        }
        #endregion

        #region OrgPaymentEnableFromPPN

        [Authorize(Roles = "Admin")]
        public ActionResult GetOrgPaymentEnableList(string name)
        {
            var data = _organizationService.GetOrgPaymentEnableList(name);
            return View(data);
        }

        [Authorize(Roles = "Admin")]
        public ActionResult EditOrgPaymentEnable(OrgPaymentEnableModel input)
        {
            return View(input);
        }

        [HttpPost]
        [Authorize(Roles = "Admin")]
        public ActionResult SaveOrgPaymentEnable(OrgPaymentEnableModel input)
        {
            var model = new OrgPaymentEnable_UpdateModel();
            if (ModelState.IsValid)
            {
                model.OrganizationId = input.OrganizationId;
                model.OrgDomain = input.OrgDomain;
                model.EnableEventFee = input.EnableEventFee;
                model.EnableCashNCheque = input.EnableCashNCheque;
                model.EnableLicenseFee = input.EnableLicenseFee;
                model.EnableOrgMembershipFee = input.EnableOrgMembershipFee;
                model.EnableStationReservation = input.EnableStationReservation;
                model.EnableOrgAccessToken = input.EnableOrgAccessToken;
            }
            
            _organizationService.OrgPaymentEnableUpdate(model);

            
            if (model.MsgType == "OK")
            {
                return RedirectToAction("GetOrgPaymentEnableList", new { orgId = model.OrganizationId });
            }
            else
            {
                ViewBag.Message = model.MsgText;
            }
            return View(model);
        }
        #endregion
       
    }
}