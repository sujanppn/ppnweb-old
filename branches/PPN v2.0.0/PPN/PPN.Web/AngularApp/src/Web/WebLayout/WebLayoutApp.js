
(function () {

    var dependencies = [];

    var webAppSPA = angular.module('webAppSPA', dependencies);

    var baseUrl = $("base").first().attr("href");
    webAppSPA.constant('baseUrl', baseUrl);

    webAppSPA.controller('LogoutCtrl', ['$scope', '$http', function ($scope, $http) {

        function logOut() {
            global.clearLocalStorage();

            if (location.pathname == 'Web/Home') {
                location.reload();
            }
            else {
                location.assign(baseURL + '/Web/Home');
            }
        }

        function sessionTimeout() {
            global.clearLocalStorage();

            if (location.pathname == '/account/' || location.pathname == 'Web/Home' || location.pathname == '/' || location.pathname == '') {
                location.reload();
            }
            else {
                alert('Your session have expired. Please login to continue..');
                location.assign(baseURL + '/account/#/login');
            }
        }

        $scope.logout = function () {
            logOut();
        }

        $scope.setSessionRole = function () {
            if (localStorage['_OrgId'] !== undefined) {
                var _currentOrg = global.getMatchedPropertyByProperty(JSON.parse(localStorage['_Roles'])['ROLELIST'], 'OrganizationId', parseInt(localStorage['_OrgId']), null);
                if (_currentOrg !== null) {

                    $.get(baseURL + '/User/SetOrgRole/' + _currentOrg['RoleName'])
                    .success(function (data) {
                        location.reload();
                    })
                    .error(function (data) {
                        logOut();
                    });
                }
                else {
                    sessionTimeout();
                }
            }
            else {
                logOut();
            }
        }

        $scope.isLoggedIn = function () {
            return (typeof localStorage._Token === "undefined" || localStorage._Token === null);
        };

        $scope.gotoProfile = function () {
            if (localStorage._UserType == 'Coach') {
                window.location = baseUrl + 'admin-c#/home';
                //var setroles = function () {
                //    if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
                //        var _currentOrg = global.getMatchedPropertyByProperty(JSON.parse(localStorage['_Roles'])['ROLELIST'], 'OrganizationId', parseInt(localStorage['_OrgId']), null);
                //        if (_currentOrg !== null) {
                //            $.get(baseURL + '/User/SetOrgRole/' + _currentOrg['RoleName'])
                //            .success(function (data) {
                //                window.location = baseUrl + 'admin-c#/home';
                //            })
                //            .error(function (data) {
                //                logOut();
                //            });
                //        }
                //        else {
                //            sessionTimeout();
                //        }
                //    }
                //    else {
                //        logOut();
                //    }
                //}; setroles();

            }
            else if (localStorage._UserType == 'Player') {
                //  location.assign(baseURL + '/User/PlayerHome');
                window.location = baseUrl + 'user-p#/playerhome'
            }
            else {
                global.clearLocalStorage();
                location.assign(baseURL);
            }
        }

        $scope.setFirstWizard = function () {

            $(".reg-widget").animate({ left: '0px' });

            $(".reg-nav-step2").css({ 'background-color': '#ccc' });
            $(".rnss1").css({ 'background-color': '#ccc' });
            setTimeout(function () {
                $('.reg-wrapper').css({ 'height': $('.reg-div1').height() + 40 });
            }, 100);
            //regindex = true;
            nextindex = 0;
        };

       
    }]);
    angular.bootstrap($('#webmenu'), ['webAppSPA']);


})();


if (localStorage._Token !== undefined && localStorage._Token !== null) {
   // alert(localStorage._Token);
    $.get(apiURL + '/Values/GetCurrentDate').success(function (data) {
        if (moment(data) > moment(localStorage._TokenExpires)) {
            if (global.requestRefreshToken) {
                global.requestRefreshToken = false;
                global.renewToken();
            }
        }
    });
}
$('#nav').affix({
    offset: {
        top: $('header').height()
    }
});

