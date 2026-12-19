using PPN.Entities.Models.Measurement;
using PPN.Entities.StoredProcedures.Models;
using Repository.Pattern.Repositories;
using Service.Pattern;
using System.Linq;
using System.Collections.Generic;

namespace PPN.Service.Lookups
{

    public interface IMeasurementTypeService : IService<MeasurementType>
    {
        List<MySelectModel> GetMeasurementTypeDdl();
        
    }

    public class MeasurementTypeService : Service<MeasurementType>, IMeasurementTypeService
    {
        public MeasurementTypeService(IRepositoryAsync<MeasurementType> repository)
            : base(repository)
        {
        }
        public List<MySelectModel> GetMeasurementTypeDdl()
        {
            return this.Query(x => x.DeletedDate == null).Select(x => new MySelectModel() { Id = x.TypeId, Value = x.MeasurementName }).OrderBy(x => x.Value).ToList();
        }

        
    }

    public interface IMeasurementMapService : IService<MeasurementMap>
    {
        IQueryable<MeasurementMap> GetMeasurementUnitsByType(int typeId);
    }

    public class MeasurementMapService : Service<MeasurementMap>, IMeasurementMapService
    {
        public MeasurementMapService(IRepositoryAsync<MeasurementMap> repository)
            : base(repository)
        {
        }

        public IQueryable<MeasurementMap> GetMeasurementUnitsByType(int typeId)
        {
            return this.Queryable().Where(x => x.MeasurementTypeId == typeId && x.DeletedDate == null);
        }
    }

    public interface IMeasurementUnitService : IService<MeasurementUnit>
    {
        Dictionary<int, string> GetMeasurementUnitDdl(int measurementTypeId);
        List<HierarchicalSelectModel> GetMeasurementUnits();
    }

    public class MeasurementUnitService : Service<MeasurementUnit>, IMeasurementUnitService
    {
        private readonly IMeasurementMapService _measurementMapService;
        public MeasurementUnitService(IRepositoryAsync<MeasurementUnit> repository, IMeasurementMapService measurementMapService)
            : base(repository)
        {
            _measurementMapService = measurementMapService;
        }

        public Dictionary<int,string> GetMeasurementUnitDdl(int measurementTypeId)
        {
            var unitmaps = _measurementMapService.GetMeasurementUnitsByType(measurementTypeId);
            var units = this.Queryable().Where(x => x.DeletedDate == null && x.IsActive);

            var query = from u in units
                        join m in unitmaps on u.MeasurementId equals m.MeasurementUnitId
                        select new
                        {
                            Id = u.MeasurementId,
                            Value = !string.IsNullOrEmpty(u.ShortName)?u.ShortName:u.UnitName
                        };
                        
            return query.ToDictionary(x=> x.Id, y=> y.Value);
        }
        public List<HierarchicalSelectModel> GetMeasurementUnits()
        {
            var unitmaps = _measurementMapService.Queryable().Where(x => x.DeletedDate == null && x.IsActive);
            var units = this.Queryable().Where(x => x.DeletedDate == null && x.IsActive);

            var query = from u in units
                        join m in unitmaps on u.MeasurementId equals m.MeasurementUnitId
                        select new HierarchicalSelectModel
                        {
                            Id = u.MeasurementId,
                           Value = !string.IsNullOrEmpty(u.ShortName)?u.ShortName:u.UnitName,
                            ParentId = m.MeasurementTypeId
                        };
            return query.ToList();
        }
    }

   

}
