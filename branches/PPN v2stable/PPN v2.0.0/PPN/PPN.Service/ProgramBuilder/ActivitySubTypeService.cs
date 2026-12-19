using System.Collections.Generic;
using System.Linq;
using PPN.Entities.Models.ProgramBuilder;
using PPN.Entities.StoredProcedures.Models;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.ProgramBuilder
{
    public interface IActivitySubTypeService : IService<ActivitySubType>
    {
        List<MySelectModel> GetActivitySubTypesDdl();
        List<MySelectModel> GetActivitySubTypesDdl(int activityTypeId, int? sportsId);
    }

    public class ActivitySubTypeService : Service<ActivitySubType>, IActivitySubTypeService
    {
        public ActivitySubTypeService(IRepositoryAsync<ActivitySubType> repository)
            : base(repository)
        {
        }

        public List<MySelectModel> GetActivitySubTypesDdl()
        {
            return Query(x => x.DeletedDate == null).Select(x => new MySelectModel { Id = x.ActivitySubTypeId, Value = x.ActivitySubTypeName }).OrderBy(x => x.Value).ToList();
        }


        public List<MySelectModel> GetActivitySubTypesDdl(int activityTypeId, int? sportsId)
        {
            return Query(x => x.DeletedDate == null && x.PBActivityTypeId == activityTypeId && x.SportsId == sportsId).Select(x => new MySelectModel { Id = x.ActivitySubTypeId, Value = x.ActivitySubTypeName }).OrderBy(x => x.Value).ToList();
        }
    }

    public interface IActivityClassificationService : IService<ActivityClassification>
    {
        List<MySelectModel> GetActivityClassificationsDdl();
        List<MySelectModel> GetActivityClassificationsDdl(int activityTypeId, int? sportsId);
    }

    public class ActivityClassificationService : Service<ActivityClassification>, IActivityClassificationService
    {
        public ActivityClassificationService(IRepositoryAsync<ActivityClassification> repository)
            : base(repository)
        {
        }

        public List<MySelectModel> GetActivityClassificationsDdl()
        {
            return Query(x => x.DeletedDate == null).Select(x => new MySelectModel { Id = x.ActivityClassificationId, Value = x.ActivityClassificationName }).OrderBy(x => x.Value).ToList();
        }

        public List<MySelectModel> GetActivityClassificationsDdl(int activityTypeId, int? sportsId)
        {
            return Query(x => x.DeletedDate == null && x.PBActivityTypeId == activityTypeId && x.SportsId == sportsId).Select(x => new MySelectModel { Id = x.ActivityClassificationId, Value = x.ActivityClassificationName }).OrderBy(x => x.Value).ToList();
        }
    }

    public interface IBodyPartsService : IService<BodyParts>
    {
        List<MySelectModelWithLookup> GetBodyPartsDdl();
    }

    public class BodyPartsService : Service<BodyParts>, IBodyPartsService
    {
        public BodyPartsService(IRepositoryAsync<BodyParts> repository)
            : base(repository)
        {
        }

        public List<MySelectModelWithLookup> GetBodyPartsDdl()
        {
            return Query(x => x.DeletedDate == null).Select(x => new MySelectModelWithLookup { Id = x.BodyPartId, Value = x.BodyPartName,LookupName = x.LookupName}).OrderBy(x => x.Value).ToList();
        }
    }

    public interface IIntensityService : IService<Intensity>
    {
        List<MySelectModel> GetIntensitysDdl();
    }

    public class IntensityService : Service<Intensity>, IIntensityService
    {
        public IntensityService(IRepositoryAsync<Intensity> repository)
            : base(repository)
        {
        }

        public List<MySelectModel> GetIntensitysDdl()
        {
            return Query(x => x.DeletedDate == null).Select(x => new MySelectModel { Id = x.IntensityId, Value = x.IntensityName }).OrderBy(x => x.Value).ToList();
        }
    }

    public interface IPbSkillLevelService : IService<PBSkillLevel>
    {
        List<MySelectModel> GetPbSkillLevelsDdl();
    }

    public class PbSkillLevelService : Service<PBSkillLevel>, IPbSkillLevelService
    {
        public PbSkillLevelService(IRepositoryAsync<PBSkillLevel> repository)
            : base(repository)
        {
        }

        public List<MySelectModel> GetPbSkillLevelsDdl()
        {
            return Query(x => x.DeletedDate == null).Select(x => new MySelectModel { Id = x.PBSkillLevelId, Value = x.SkillLevelName }).OrderBy(x => x.Value).ToList();
        }
    }

    public interface IEquipmentsService : IService<Equipments>
    {
        List<MySelectModel> GetEquipmentsDdl();
    }

    public class EquipmentsService : Service<Equipments>, IEquipmentsService
    {
        public EquipmentsService(IRepositoryAsync<Equipments> repository)
            : base(repository)
        {
        }

        public List<MySelectModel> GetEquipmentsDdl()
        {
            return Query(x => x.DeletedDate == null).Select(x => new MySelectModel { Id = x.EquipmentId, Value = x.EquipmentName }).OrderBy(x => x.Value).ToList();
        }
    }
}
