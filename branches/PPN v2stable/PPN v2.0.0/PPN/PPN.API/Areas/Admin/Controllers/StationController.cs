using System.Linq;
using System.Web.Mvc;
using PPN.Entities.StoredProcedures.Models.Reservation;
using PPN.Service.Reservation;
using PPN.Service.User;
using Repository.Pattern.UnitOfWork;

namespace PPN.API.Areas.Admin.Controllers
{
    [Authorize(Users = "admin")]
    public class StationController : Controller
    {
        private readonly IUnitOfWorkAsync _unitOfWorkAsync;
        private readonly IOrganizationInfoService _organizationInfoService;
        private readonly IStationService _stationService;
        public StationController(IStationService stationService)
        {
            _stationService = stationService;
        }

        public ActionResult Index()
        {
            return RedirectToAction("StationTypeList");
        }
       
        public ActionResult StationTypeList()
        {
            var data = _stationService.GetStationTypeSelectList(0, true);
            return View(data);
        }

        [HttpGet]
        public ActionResult StationTypeUpdate(int id=0)
        {
            if(id==0)
                return View(new StationTypeSelectListModel());
            var data = _stationService.GetStationTypeSelectList(id).FirstOrDefault();
            return View(data??new StationTypeSelectListModel());
        }
        [HttpPost]
        public ActionResult StationTypeUpdate(StationTypeSelectListModel model)
        {
            var inputModel = new StationTypeSaveInputModel {ActionType = "CREATE"};
            if(model.StationTypeId>0)
            inputModel.ActionType = "UPDATE";
            inputModel.StationTypeId = model.StationTypeId;
            inputModel.IsActive = model.IsActive;
            inputModel.LookupName = model.LookupName;
            inputModel.StationTypeName = model.StationTypeName;
           _stationService.StationTypeUpdate(ref inputModel);
            if (inputModel.MsgType == "OK")
                return RedirectToAction("StationTypeList");
            ModelState.AddModelError("",inputModel.MsgText);
            return View(model);
        }


        public ActionResult StationTypeDelete(int id)
        {
            var data = _stationService.GetStationTypeSelectList(id).FirstOrDefault();
            if (data != null)
            {
                var model = new StationTypeSaveInputModel();
                model.ActionType = "DELETE";
                model.StationTypeId = data.StationTypeId;
                _stationService.StationTypeUpdate(ref model);
            }
            return RedirectToAction("StationTypeList");
          
        }


        
    }
}
