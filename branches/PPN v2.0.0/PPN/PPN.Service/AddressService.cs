using CodeFirstStoredProcs;
using PPN.Entities;
using PPN.Entities.Models;
using Repository.Pattern.Repositories;
using Service.Pattern;

namespace PPN.Service
{
    public interface IAddressServiceSp
    {
        void UpdateAddress(ref Address_UpdateInput input);

    }
    public class AddressServiceSp : IAddressServiceSp
    {

        private readonly PPNContextSp _ppnStoredProcs;
        public AddressServiceSp()
        {
            _ppnStoredProcs = new PPNContextSp();
        }
        public void UpdateAddress(ref Address_UpdateInput input)
        {
            var sp = new StoredProc<Address_UpdateInput>().HasName("[sp.Address.Update]");
            _ppnStoredProcs.ExecSp(sp, input);
        }

    }


    public interface IAddressService : IService<Address>
    {
    }

    public class AddressService : Service<Address>, IAddressService
    {
        public AddressService(IRepositoryAsync<Address> repository)
            : base(repository)
        {
        }
    }
}
