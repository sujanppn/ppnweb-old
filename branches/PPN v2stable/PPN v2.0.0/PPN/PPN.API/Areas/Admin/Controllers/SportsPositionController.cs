using PPN.Entities.Models.Sports;
using PPN.Service.Lookups;
using Repository.Pattern.UnitOfWork;
using System.Collections.Generic;
using System.Linq;
using System.Web.Mvc;
using PPN.Service.Sports;

namespace PPN.API.Areas.Admin.Controllers
{
    [Authorize(Users = "admin")]
    public class SportsPositionController : Controller
    {
        private readonly IUnitOfWorkAsync _unitOfWorkAsync;
      //  private readonly ISportsPositionService _sportsPositionService;
        private readonly ISportsTypeService _sportsTypeService;
        private readonly IPositionService _positionService;
        public SportsPositionController(IUnitOfWorkAsync unitOfWorkAsync, ISportsTypeService sportsTypeService,
                IPositionService positionService
            )
        {
            _unitOfWorkAsync = unitOfWorkAsync;
          //  _sportsPositionService = sportsPositionService;
            _sportsTypeService = sportsTypeService;
            _positionService = positionService;
        }
        //
        // GET: /Admin/SportPosition/
        public ActionResult Index()
        {
            List<SportsType> sportsTypes = _sportsTypeService.Query(x => x.DeletedDate == null).Select().ToList();
            ViewBag.Sports = sportsTypes.ToDictionary(x => x.SportsId, y=> y.SportsName);
            //SportsPositionViewModel model = new SportsPositionViewModel();
            //model.SportsId =  sportsTypes.First().SportsId;
            //List<SportsPosition> sportsPositions = _sportsPositionService.Query(x => x.DeletedDate == null && x.SportsId == model.SportsId).Include(x => x.SportsType).Include(x => x.Position).Select().ToList();//ToDictionary(x => x.PositionId, y => y.PositionName);
            //model.Positions = sportsPositions;
            return View(sportsTypes.First().SportsId);
        }

        public ActionResult LoadSportWisePositions(int sportsId)
        {
            return Content("Check this action");
           // List<SportsPosition> sportsPositions = _sportsPositionService.Query(x => x.DeletedDate == null && x.SportsId == sportsId).Include(x => x.Position).Select().ToList();//ToDictionary(x => x.PositionId, y => y.PositionName);
            //return PartialView("_sportsWisePositions",sportsPositions);
        }

        public ActionResult AddSportPosition()
        {
            List<SportsType> sportsTypes = _sportsTypeService.Query(x => x.DeletedDate == null).Select().ToList();
            ViewBag.Sports = sportsTypes.ToDictionary(x => x.SportsId, y => y.SportsName);
            Dictionary<int, string> positions = _positionService.Query(x => x.DeletedDate == null).Select().ToDictionary(x => x.PositionId, y => y.PositionName);
            ViewBag.Positions = positions;
           // var model = new SportsPosition();
            return View();
        }

        //[HttpPost]
        //[ValidateInput(false)]
        //public ActionResult AddSportPosition(SportsPosition model)
        //{
        //    if (ModelState.IsValid)
        //    {
        //        var existingSportPosition = _sportsPositionService.Query(x => x.SportsId == model.SportsId && x.PositionId == model.PositionId && x.DeletedDate == null).Select().FirstOrDefault();
        //        if (existingSportPosition == null)
        //        {
        //            model.CreatedDate = DateTime.UtcNow;
        //            _sportsPositionService.Insert(model);
        //            _unitOfWorkAsync.SaveChanges();
        //        } 
                
        //        return RedirectToAction("Index");
        //    }
        //    return View(model);
        //}

        [HttpPost]
        public ActionResult DeleteSportPosition(int sportsId, int positionId)
        {

            return Content("Check this action");
            //var sportsPosition = _sportsPositionService.Query(x => x.DeletedDate == null && x.SportsId == sportsId && x.PositionId == positionId).Select().FirstOrDefault();

            //if (sportsPosition != null)
            //{
            //    _sportsPositionService.DeleteTemp(sportsPosition, null);
            //    _unitOfWorkAsync.SaveChanges();
            //}

            //return RedirectToAction("LoadSportWisePositions", new {sportsId = sportsId});
        }
	}
}