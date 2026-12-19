//Player
(function (module) {

    module.run(['$http', function ($http) {
        $http.defaults.headers.common.Authorization = 'Bearer ' + localStorage._Token;
    }]);

    var baseUrl = $("base").first().attr("href");
    module.constant('baseUrl', baseUrl);

    module.controller('ChangePwdCtrl', ['$scope', 'API', '$timeout', 'inform', function ($scope, API, $timeout,inform) {

        $scope._m = {
            OldPassword: '',
            NewPassword: '',
            ConfirmPassword: ''
        };
        if (localStorage._RequirePswChange === true || localStorage._RequirePswChange === "true") {
            $timeout(function () {
                $('#alert-warningPswId').show();
            }, 200);

        } else {
            //$timeout(function () {
                $('#alert-warningPswId').hide();
           // }, 500);
        }

        $scope.submitNewPwd = function () {
            if ($scope._m.NewPassword === 123456 || $scope._m.NewPassword === '123456') {
                inform.add("<span>Default password cannot be used as New Password. Please try again.</span>", { "type": "danger", "ttl": 0, "html": true });
                return;
            }
            var isModelValid = true;
            if (isModelValid) {
                API.post('/Account/ChangePassword', JSON.stringify($scope._m)).then(function (data) {
                    $scope._m = {};
                    $('#change-password').modal('hide');
                    $('#alert-warningPswId').hide();
                    localStorage.removeItem('_RequirePswChange');
                });
            }
        };


        $scope.cancleBtnClicked = function () {
            localStorage.removeItem('_RequirePswChange');
        };

    }]);

    module.controller('SecurityQtnCtrl', ['$scope', 'API', function ($scope, API) {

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

    module.controller('AccoutSettingCtrl', ['$scope', 'API', function ($scope, API) {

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

        }; //GetCurrentUserEmain();

        $scope.fromOuterScope = function () {

            GetCurrentUserEmail();
        };

        $scope.changeUsernameSetting = function () {


            if (confirm('You need to sign in again with your new username. Do you still want to continue the process ?')) {

                API.post('/Account/ChangeUserName', JSON.stringify($scope._asUser)).then(function (data) {
                    $scope._asUser = {};

                    setTimeout(function () {

                        global.clearLocalStorage();
                        location.assign(baseURL + '/account/#/login');

                    }, 1500);
                });
            }
        };

        $scope.deleteAccount = function () {
            if (confirm('Are you sure want to delete your account?')) {

                API.delete('/Profile/DeletePlayerProfile').then(function (data) {
                    setTimeout(function () {
                        global.clearLocalStorage();
                        location.assign(baseURL + '/account/#/login');
                    }, 1500);
                });
            }
        };

        $scope.changeEmailSetting = function () {
            API.post('/Account/ChangeEmail', JSON.stringify($scope._asEmail)).then(function (data) {
                $scope._asEmail = {};
            });
        };

    }]);

    angular.bootstrap($('#black-barCommonView'), ['LayoutcommomPlayer']);

})(angular.module('LayoutcommomPlayer', ['angularMoment', 'ngSanitize', 'CommonModule', 'ngRoute', 'inform']));