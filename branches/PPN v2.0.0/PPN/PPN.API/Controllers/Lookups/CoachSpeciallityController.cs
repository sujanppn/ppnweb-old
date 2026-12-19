using System.Collections.Generic;
using System.Linq;
using System.Web.Http;
using PPN.API.Models.Coach;
using PPN.Service.Coach;

namespace PPN.API.Controllers.Lookups
{
    [RoutePrefix("api/CoachSpeciality")]
    //[Authorize(Roles = "Coach")]
    public class CoachSpeciallityController : ApiController
    {
        private readonly ICoachWiseSpecialityService _coachWiseSpecialityService;
        public CoachSpeciallityController(ICoachWiseSpecialityService coachWiseSpecialityService)
        {
            _coachWiseSpecialityService = coachWiseSpecialityService;
        }

        [HttpGet]
        [Route("GetCoachSpeciality/{id}")]
        public IEnumerable<CoachWiseSpecialityModel> GetCoachSpeciality(int id)
        {
            return _coachWiseSpecialityService.Query(x => x.IsActive && x.DeletedDate == null).Select(x => new CoachWiseSpecialityModel
            { 
                CoachSpecialityId = x.CoachSpecialityId, 
                CoachId = id,
                SpecialityId = x.SpecialityId,
                Speciality = x.CoachSpeciality.Speciality,
                SpecialityOrder = x.SpecialityOrder
            }).OrderBy(x => x.SpecialityOrder).ToList();
        }
    }
}
