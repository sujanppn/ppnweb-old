using System;
using System.Collections.Generic;
using System.Linq;
using Microsoft.VisualStudio.TestTools.UnitTesting;
using Moq;
using PPN.API.Controllers;
using PPN.API.Models;
using PPN.Entities.Models.Lookups;
using PPN.Service.Lookups;
using PPN.Service.User;
using Repository.Pattern.UnitOfWork;
using PPN.Entities.StoredProcedures.Models;

namespace PPN.API.Tests.Controllers
{
    [TestClass]
    public class ValuesControllerTest
    {
        private Mock<IUnitOfWorkAsync> _unitOfWorkAsyncMock;
        private Mock<IUserInfoService> _userInfoServiceMock;
        private Mock<ICountryService> _countryServiceMock;
        private Mock<IEthnicityService> _ethnicityServiceMock;
        private Mock<IStateProvinceService> _stateProvinceServiceMock;
        private Mock<IEmailService> _emailServiceMock;
        ValuesController _valuesController;
        private List<Country> _listCountry;

        [TestInitialize]
        public void Initialize()
        {

            _unitOfWorkAsyncMock = new Mock<IUnitOfWorkAsync>();
            _userInfoServiceMock = new Mock<IUserInfoService>();
            _countryServiceMock = new Mock<ICountryService>();
            _ethnicityServiceMock = new Mock<IEthnicityService>();
            _stateProvinceServiceMock = new Mock<IStateProvinceService>();
            _emailServiceMock = new Mock<IEmailService>();
            _valuesController = new ValuesController(_countryServiceMock.Object, _stateProvinceServiceMock.Object, _ethnicityServiceMock.Object, _emailServiceMock.Object);
            _listCountry = new List<Country>
            {
                new Country(){CountryId = 1,CountryName = "Nepal",AllowsBilling = false,CreatedDate = DateTime.Now,DisplayOrder = 1,Published = true},
                new Country(){CountryId = 1,CountryName = "United States",AllowsBilling = true,CreatedDate = DateTime.Now,DisplayOrder = 1,Published = true},
                new Country(){CountryId = 1,CountryName = "Canada",AllowsBilling = true,CreatedDate = DateTime.Now,DisplayOrder = 1,Published = true},
                new Country(){CountryId = 1,CountryName = "Japan",AllowsBilling = true,CreatedDate = DateTime.Now,DisplayOrder = 1,Published = true,DeletedDate = DateTime.Now}
            };
        }
        [TestMethod]
        public void GetCountryTest()
        {
            // Arrange
            _countryServiceMock.Setup(x => x.Query(y => y.Published && y.DeletedDate == null).Select()).Returns(this._listCountry.Where(x => x.Published && x.DeletedDate == null));
            
            // Act
            List<MySelectModel> result = _valuesController.GetCountry();

            // Assert
            Assert.IsNotNull(result);
            Assert.AreEqual(3, result.Count());
            Assert.AreEqual("Nepal", result[0].Value);
            Assert.AreEqual("United States", result[1].Value);
        }
    }
}
