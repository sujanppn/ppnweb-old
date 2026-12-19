
(function (module) {

    module.controller('ConnectionCtrl', ['$scope', 'API', '$http', 'blockUI', 'inform', function ($scope, API, $http, blockUI, inform) {

        $scope.OrgList = [];

        var GetOrgList = function () {
            API.get("/Invitation/getmyorganizations", false).then(function (data) {
                if (data && data['Data']) {
                    $scope.OrgList = data['Data'];
                }
            });
        }; GetOrgList();


        $scope.saveManageProfileSetting = function () {
            var objToSaveList = [];
            angular.forEach($scope.OrgList, function (item, key) {

                var singleObj = {};
                singleObj.OrganizationId = item.Id;
                singleObj.AllowEdit = item.IsChecked;
                objToSaveList.push(singleObj);

            });
            //  alert(JSON.stringify(objToSaveList));
            API.post("/Invitation/OrgAllowEditPlayerProfile", objToSaveList).then(function (data) {

            });
        };

        $scope.callFromHtmlPage = function () {
            GetOrgList();
        };

    }]);


    module.controller('AccoutSettingCtrl', ['$scope', 'API', function ($scope, API) {

        $scope._asUser = {
            NewUserName: '',
            Password: ''
        };

        $scope._asEmail = {
            Email: '',
            Password: '',
            CurrentPassword:'',
        };

        $scope.ResetModel = function () {
            $scope._asUser = {};
            $scope._asEmail = {};
        };

        var GetCurrentUserEmail = function () {

            API.get('/Account/GetCurrentUserEmail').then(function (data) {

                if (data.Data) {

                    $scope.UserCurrentEmail = data.Data;
                }
            });

		}; GetCurrentUserEmail();

        $scope.fromOuterScope = function () {
            console.log('called');

            GetCurrentUserEmail();
        }

        $scope.changeUsernameSetting = function () {


            if (confirm('You need to sign in again with your new username. Do you still want to continue the process ?')) {

                API.post('/Account/ChangeUserName', JSON.stringify($scope._asUser)).then(function (data) {
                    $scope._asUser = {};

                    setTimeout(function () {

                        global.clearLocalStorage();
                        location.assign(baseURL + '/account/#/login');

                    }, 1500)
                });
            }
        };

        $scope.deleteAccount = function () {
            if (confirm('Are you sure want to delete your account?')) {
                API.delete('/Profile/DeletePlayerProfile/' + $scope._asEmail.CurrentPassword).then(function (data) {
                    setTimeout(function () {
                        global.clearLocalStorage();
                        location.assign(baseURL + '/account/#/login');
                    }, 1500)
                });
            }
        };

        $scope.changeEmailSetting = function () {
            API.post('/Account/ChangeEmail', JSON.stringify($scope._asEmail)).then(function (data) {
				$scope._asEmail = {};
			});
			setTimeout(function () { GetCurrentUserEmail();  }, 300);

        };

    }]);

})(angular.module('PlayerModuleSPA'));

