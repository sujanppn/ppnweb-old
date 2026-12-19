using System.Collections.Generic;
using System.Linq;
using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.Core;
using PPN.Entities.Models.ProgramBuilder;
using PPN.Entities.StoredProcedures.Models;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service.ProgramBuilder
{
    public interface IPbActivityTypeService : IService<PBActivityType>
    {
        List<MySelectModel> GetActivityTypeDdl();
        List<MySelectModel> GetActivityTypeDdl(int templateCategoryId);
        string GetActivityTypeName(int activityTypeId);

      //  void PlayerDailyActivityLogUpdate(ref PlayerDailyActivityLog_UpdateInput input);
    }

    public class PbActivityTypeService : Service<PBActivityType>, IPbActivityTypeService
    {
        IPbTemplateCategoryActivityTypeService _pbTemplateCategoryActivityTypeService;
        public PbActivityTypeService(IRepositoryAsync<PBActivityType> repository, IPbTemplateCategoryActivityTypeService pbTemplateCategoryActivityTypeService)
            : base(repository)
        {
            _pbTemplateCategoryActivityTypeService = pbTemplateCategoryActivityTypeService;
        }

        public List<MySelectModel> GetActivityTypeDdl()
        {
            return Query(x => x.DeletedDate == null && x.IsActive).Select(x => new MySelectModel { Id = x.PBActivityTypeId, Value = x.ActivityTypeName }).OrderBy(x => x.Value).ToList();
        }

        public List<MySelectModel> GetActivityTypeDdl(int templateCategoryId)
        {
            if (templateCategoryId == 0)
            {
                return this.GetActivityTypeDdl();
            }

            var mappingQuery = _pbTemplateCategoryActivityTypeService.Query(x => x.DeletedDate == null).Select();
            var activityTypeQuery = this.Query(x => x.DeletedDate == null).Select();

            var query = from m in mappingQuery
                        join a in activityTypeQuery on m.PBActivityTypeId equals a.PBActivityTypeId
                        where m.PBTemplateCategoryId == templateCategoryId && a.IsActive
                        select new MySelectModel()
                        {
                            Id = a.PBActivityTypeId,
                            Value = a.ActivityTypeName
                        };

            return query.ToList();
        }

        public string GetActivityTypeName(int activityTypeId)
        {
            return this.Query(x => x.DeletedDate == null && x.IsActive && x.PBActivityTypeId == activityTypeId).Select(x => x.ActivityTypeName).FirstOrDefault();
        }

        //public void PlayerDailyActivityLogUpdate(ref PlayerDailyActivityLog_UpdateInput input)
        //{
        //    var sp = new StoredProc<PlayerDailyActivityLog_UpdateInput>().HasName("[sp.Discount.Update]");
        //    _ppnStoredProcs.ExecSp(sp, model);
        //}
    }

    public interface IPbActivityCategoryService : IService<PBActivityCategory>
    {
        List<MySelectModel> GetActivityCategoryDdl(int activityTypeId);
        List<MySelectModel> GetActivityCategoryDdl(int activityTypeId, int? sportsId);
        List<MySelectModel> GetActivityCategoryDdl(int templateCategoryId, int activityTypeId, int? sportsId);
    }

    public class PbActivityCategoryService : Service<PBActivityCategory>, IPbActivityCategoryService
    {
        private readonly IPbActivityTypeCategoryService _pbActivityTypeCategoryService;
        public PbActivityCategoryService(IRepositoryAsync<PBActivityCategory> repository, IPbActivityTypeCategoryService pbActivityTypeCategoryService)
            : base(repository)
        {
            _pbActivityTypeCategoryService = pbActivityTypeCategoryService;
        }

        public List<MySelectModel> GetActivityCategoryDdl(int activityTypeId)
        {
            return Query(x => x.DeletedDate == null && x.IsActive && x.PBActivityTypeId == activityTypeId).Select(x => new MySelectModel { Id = x.PBActivityCategoryId, Value = x.ActivityCategoryName }).OrderBy(x => x.Value).ToList();
        }

        public List<MySelectModel> GetActivityCategoryDdl(int activityTypeId, int? sportsId)
        {
            //hard code fixes for email: Can we make sure programs / Activities for Baseball are also available for Softball?  Is that easier to do?  Baseball and softball are basically the same sport using the same processes and same programs... 
            if (sportsId == 20)
            {
                return Query(x => x.DeletedDate == null && x.IsActive && x.PBActivityTypeId == activityTypeId && (x.SportsId == sportsId||x.SportsId==1)).Select(x => new MySelectModel { Id = x.PBActivityCategoryId, Value = x.ActivityCategoryName }).OrderBy(x => x.Value).ToList();

            }
            else
            return Query(x => x.DeletedDate == null && x.IsActive && x.PBActivityTypeId == activityTypeId && x.SportsId == sportsId).Select(x => new MySelectModel { Id = x.PBActivityCategoryId, Value = x.ActivityCategoryName }).OrderBy(x => x.Value).ToList();
        }

        public List<MySelectModel> GetActivityCategoryDdl(int templateCategoryId, int activityTypeId, int? sportsId)
        {
            var mappingQuery = _pbActivityTypeCategoryService.Query(x => x.DeletedDate == null).Select();
            var activityCategoryQuery = this.Query(x => x.DeletedDate == null).Select();

            var query = from m in mappingQuery
                        join a in activityCategoryQuery on new { m.PBActivityCategoryId, m.PBActivityTypeId, m.SportsId } equals new { a.PBActivityCategoryId, a.PBActivityTypeId, a.SportsId }
                        where m.PBTemplateCategoryId == templateCategoryId && m.PBActivityTypeId == activityTypeId && (m.SportsId == sportsId || m.SportsId == null)
                        select new MySelectModel()
                        {
                            Id = a.PBActivityCategoryId,
                            Value = a.ActivityCategoryName
                        };
            return query.ToList().OrderBy(x=>x.Value).ToList();
        }
    }

    public interface IActivityGroupService : IService<ActivityGroup>
    {
        List<MySelectModel> GetActivityGroupDdl(int? sportsId, int? templateCategoryId);

        IPagedList<ActivityGroupPage> ActivityGroupWithPaging(int pageIndex, int pageSize);
    }

    public class ActivityGroupService : Service<ActivityGroup>, IActivityGroupService
    {
        private readonly IRepositoryAsync<ActivityGroup> _repository;
        private readonly PPNContextSp _ppnStoredProcs;
        public ActivityGroupService(IRepositoryAsync<ActivityGroup> repository)
            : base(repository)
        {
            _repository = repository;
            _ppnStoredProcs = new PPNContextSp();
        }

       
        public List<MySelectModel> GetActivityGroupDdl(int? sportsId, int? templateCategoryId)
        {
            return Query(x => x.DeletedDate == null && (x.SportsId == sportsId || x.SportsId == null) && (x.PBTemplateCategoryId == templateCategoryId || x.PBTemplateCategoryId == null)).Select(x => new MySelectModel { Id = x.ActivityGroupId, Value = x.ActivityGroupName }).OrderBy(x => x.Value).ToList();
        }


        public virtual IPagedList<ActivityGroupPage> ActivityGroupWithPaging(int pageIndex, int pageSize)
        {

            var sp = new StoredProc("[ActivityGroupForApi]", typeof(ActivityGroupPage));
           
            var rl = _ppnStoredProcs.ExecSp(sp);
            var data = rl.ToList<ActivityGroupPage>().Where(x => x.DeletedDate == null).ToList();
            var activityGroupList = new PagedList<ActivityGroupPage>(data, pageIndex, pageSize);
            return activityGroupList;
        }



    }

   
    public interface IPbTemplateCategoryService : IService<PBTemplateCategory>
    {
        List<MySelectModelWithLookup> GetTemplateCategoryDdl(bool foractivitybuilder=false);
    }

    public class PbTemplateCategoryService : Service<PBTemplateCategory>, IPbTemplateCategoryService
    {
        public PbTemplateCategoryService(IRepositoryAsync<PBTemplateCategory> repository)
            : base(repository)
        {
        }

        public List<MySelectModelWithLookup> GetTemplateCategoryDdl(bool foractivitybuilder = false)
        {
            if (foractivitybuilder)
            {
                return Query(x => x.DeletedDate == null && x.IsActive && x.ForActivityBuilder == true).Select(x => new MySelectModelWithLookup { Id = x.PBTemplateCategoryId, Value = x.PBTemplateCategoryName, LookupName = x.LookupName }).OrderBy(x => x.Value).ToList();
            }
            return Query(x => x.DeletedDate == null && x.IsActive).Select(x => new MySelectModelWithLookup { Id = x.PBTemplateCategoryId, Value = x.PBTemplateCategoryName,LookupName = x.LookupName}).OrderBy(x => x.Value).ToList();
        }
    }

    public interface IPbTemplateCategoryActivityTypeService : IService<PBTemplateCategoryActivityType>
    {
    }

    public class PbTemplateCategoryActivityTypeService : Service<PBTemplateCategoryActivityType>, IPbTemplateCategoryActivityTypeService
    {
        public PbTemplateCategoryActivityTypeService(IRepositoryAsync<PBTemplateCategoryActivityType> repository)
            : base(repository)
        {
        }
    }

    public interface IPbActivityTypeCategoryService : IService<PBActivityTypeCategory>
    {
    }

    public class PbActivityTypeCategoryService : Service<PBActivityTypeCategory>, IPbActivityTypeCategoryService
    {
        public PbActivityTypeCategoryService(IRepositoryAsync<PBActivityTypeCategory> repository)
            : base(repository)
        {
        }
    }
    public interface IPbActivityService : IService<PBActivity>
    {
    }

    public class PbActivityService : Service<PBActivity>, IPbActivityService
    {
        public PbActivityService(IRepositoryAsync<PBActivity> repository)
            : base(repository)
        {
        }
    }
}
