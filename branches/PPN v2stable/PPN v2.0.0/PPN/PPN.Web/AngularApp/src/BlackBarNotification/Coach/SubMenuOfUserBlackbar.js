(function () {

    var commonAppLogin = angular.module('commonAppLogin', ['angularMoment', 'ngSanitize', 'CommonModule', 'ngRoute', 'inform']);

    commonAppLogin.run(['$http', function ($http) {
        $http.defaults.headers.common.Authorization = 'Bearer ' + localStorage._Token;
    }]);

    commonAppLogin.controller('ChangePwdCtrl', ['$scope', 'API', 'inform', function ($scope, API, inform) {

        $scope._m = {
            OldPassword: '',
            NewPassword: '',
            ConfirmPassword: ''
        };

        $scope.submitNewPwd = function () {
            var isModelValid = true;
            if (isModelValid) {
                API.post('/Account/ChangePassword', JSON.stringify($scope._m)).then(function (data) {
                    $scope._m = {};
                    $('#change-password').modal('hide');
                }, function (res) {
                });
            }
        }

    }]);

    commonAppLogin.controller('SecurityQtnCtrl', ['$scope', 'API', function ($scope, API) {

        $scope.password = '';
        $scope._d = {};
        $scope._m = {
            Question1: '',
            Answer1: '',
            Question2: '',
            Answer2: '',
            Token: ''
        };

        $scope._verifyPassword = function () {

            var isValid = true;
            if (isValid) {
                API.post('/Settings/GetUserQuestions', "'" + $scope.password + "'", { ShowSuccessMessage: false }).then(function (data) {
                    //console.log(data.Token);
                    $scope._d = data;
                    $scope._m.Question1 = data.Question1;
                    $scope._m.Question2 = data.Question2;
                    $scope._m.Answer1 = data.Answer1;
                    $scope._m.Answer2 = data.Answer2;
                    $scope._m.Token = data.Token;
                    $scope.password = '';
                    $('#security-qtn').modal('show');
                });
            }
        };

        $scope._saveSecurityQtnAns = function () {
            //console.log($scope._m);
            var isValid = true;
            if (isValid) {
                API.post('/Settings/SaveUserQuestions', JSON.stringify($scope._m)).then(function (data) {
                    $('#security-qtn').modal('hide');
                    $scope._m = {};
                    $scope._d = {};
                    $scope.password = '';
                });
            }
        };

    }]);

    commonAppLogin.controller('AccoutSettingCtrl', ['$scope', 'API', function ($scope, API) {

        $scope._asUser = {
            NewUserName: '',
            Password: ''
        };

        $scope._asEmail = {
            Email: '',
            Password: ''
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

        };// GetCurrentUserEmain();

        $scope.fromOuterScope = function () {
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

        $scope.changeEmailSetting = function () {
            API.post('/Account/ChangeEmail', JSON.stringify($scope._asEmail)).then(function (data) {
                $scope._asEmail = {};
			});
			setTimeout(function () {
				GetCurrentUserEmail();
			}, 300);
        };


    }]);

    commonAppLogin.controller('NotificationSettingCtrl', ['$scope', 'API', function ($scope, API) {

        $scope.fromOuterScope = function () {
          
            
        }


    }]);

    angular.bootstrap($('#subMenuOfBalckBarUsers'), ['commonAppLogin']);

})();