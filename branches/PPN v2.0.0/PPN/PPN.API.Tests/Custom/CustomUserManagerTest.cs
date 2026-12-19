using System;
using Microsoft.VisualStudio.TestTools.UnitTesting;
using PPN.API.Helper;
using PPN.API.ViewModelService;
using Moq;
using PPN.Entities;
using PPN.Entities.Models.User;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace PPN.API.Tests.Custom
{
    [TestClass]
    public class CustomUserManagerTest
    {
        [TestMethod]
        public void HashPasswordTest()
        {
            var hashedPassword = EncryptionHelper.Encrypt("123456");

            Assert.AreEqual(hashedPassword, "COd9PeCwQpu6jge8zvTbfw==");
        }

        [TestMethod]
        public void TestLoginByUsernamePassword()
        {
            var _ppnContextMock = new Mock<PPNContext>();
            var userStoreMock = new Mock<UserInfoStore<UserInfo>>(_ppnContextMock.Object);
            
            var dallasUser = new UserInfo(){
                                    DefUserId="123",
                                    CreatedDate = DateTime.Now,
                                    EditionCategoryId = 1,
                                    EmailVerified = true,
                                    FirstName = "Glen",
                                    Id = "3",
                                    InitialPasswordChange = false,
                                    LastName = "Noessen",
                                    ObjectState = Repository.Pattern.Infrastructure.ObjectState.Unchanged,
                                    PreventLogin= false,
                                    ReferenceFrom= "Internet",
                                    RegisterDate = DateTime.UtcNow.AddDays(-7),
                                    UserCode = new Guid("FCC5FDDB-78B6-4283-800F-0DBBF5D4A96E"),
                                    UserEmail = "dallas@gmail.com",
                                    UserId = 3,
                                    UserName = "dallas",
                                    UserPassword = "COd9PeCwQpu6jge8zvTbfw==",
                                    UserStatus = 0
                                };

            userStoreMock.Setup(x => x.FindByNameAsync(It.IsAny<string>())).Returns(Task<UserInfo>.Factory.StartNew(() =>
                {
                    return dallasUser;
                }));
            var UserManager = new CustomUserManager(userStoreMock.Object);

            var validUser = UserManager.FindAsync("dallas", "123456");
            Assert.IsNotNull(validUser.Result);
            Assert.AreEqual("dallas", validUser.Result.UserName);

            var invalidUser = UserManager.FindAsync("dallas", "111111");
            Assert.IsNull(invalidUser.Result);
        }
    }
}
