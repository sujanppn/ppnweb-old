

(function () {

    var dependencies =
        [
        'ngRoute',
        'blockUI',
        'CommonModule',
        'ngSanitize',
        'inform',
        'showdown',
        'ngAnimate'
        ];

    var app = angular.module('InviteWebApp', dependencies);

    var baseUrl = $("base").first().attr("href");
    app.constant('baseUrl', baseUrl);

    angular.module('InviteWebApp').controller('ResponseInviteCtrl', ['$scope', '$http', '$location', 'API', function ($scope, $http, $location, API) {

        function _clnInviteRecords() {
            try {
                localStorage.removeItem('_InviteEmail');
                localStorage.removeItem('_InviteMemberTypeId');
                localStorage.removeItem('JoinType');
                localStorage.removeItem('_usertype');
            } catch (e) {
                console.log(e);
            }

        };

        $scope._isLoggedIn = localStorage['_Token'] ? true : false;

        $scope.orgBrandImg = '';
        $scope.orgLogo = '';

        $scope._invite = {
            InviteStatus: '',
            JoinType: '',
            InviteeEmail: '',
            InvitationGuid: '',
            MsgType: '',
            MsgText: '',
            MsgStatus: ''
        };
        $scope._orgInfo = {};
        $scope._showBrandImg = false;

        var dummyOrgLogoURL = baseURL + '/Content/images/dummy-org-img.jpg';
        var dummyOrgBrandImageURL = baseURL + '/WebContent/assets/images/slider/Slider3G.jpg';

        $scope.ShowMessage = '';
        var path = $location.search();

        var id = path.id;

        _clnInviteRecords();


        var getOrgInformations = function () {
            if (path && path.oid && path.oid != 0 && path.oid != '' && path.oid != null && path.oid != '0') {
                API.get('/OrgPublic/GetInfoByOrgId/' + path.oid, { ShowLoader: true }).then(function (data) {

                    $scope._orgInfo = data.Data;

                    if ($scope._orgInfo.ProfilePhoto && $scope._orgInfo.ProfilePhoto != '' && $scope._orgInfo.ProfilePhoto != null) {
                        $scope.orgLogo = $scope._orgInfo.ProfilePhoto;
                    } else {
                        $scope.orgLogo = dummyOrgLogoURL;
                    }


                    if ($scope._orgInfo.BrandImage && $scope._orgInfo.BrandImage != '' && $scope._orgInfo.BrandImage != null) {
                        $scope._showBrandImg = true;
                        $scope.orgBrandImg = $scope._orgInfo.BrandImage + '?d=' + (new Date()).getMilliseconds();
                    }
                    else if ($scope._orgInfo.PrimaryColor !== '' && $scope._orgInfo.PrimaryColor !== null) {
                        $scope._showBrandImg = false;
                    }
                    else {
                        $scope._showBrandImg = true;
                        $scope.orgBrandImage = dummyOrgBrandImageURL;
                    }

                }, function (data) {
                    $scope._orgInfo.ProfilePhoto = '';
                    $scope.orgLogo = dummyOrgLogoURL;
                });
            }

        }; getOrgInformations();

        $http.get(apiURL + '/Join/ByInvite/' + id).then(function (r, s) {

            $scope._invite = r.data;
            if ($scope._invite.MsgStatus == 'ACCEPTED') {

                localStorage._InviteEmail = $scope._invite.InviteeEmail;
                if ($scope._invite.JoinType == "PL") {
                    localStorage._InviteMemberTypeId = 1;
                    localStorage._InviteEditionCategoryId = 1;
                    localStorage._usertype = "Register as a Player";
                }
                else {
                    localStorage._InviteMemberTypeId = 2;
                    localStorage._InviteEditionCategoryId = 2;
                    localStorage._usertype = "Register as a Coach";
                }

                //location.assign(baseURL + 'account/#/register');
            }
            else if ($scope._invite.MsgStatus == 'JOINED') {
                $scope.ShowMessage = 'Please Login to Continue..';
            }
            else {
                $scope.ShowMessage = "\n" + $scope._invite.MsgText;
            }

        }, function (r, s) {
            $scope.ShowMessage = "Invalid URL";
        });

        $scope.goToRegisterPage = function () {
            location.assign(baseURL + '/account/#/register');
        }

        $scope.JoinInOrganization = function () {
            localStorage._OrgBrandImg = $scope.orgBrandImg;
            localStorage._OrgLogoPublic = $scope.orgLogo;
            window.open(baseURL + '/account/#/register?jorgId=' + $scope._orgInfo.OrganizationId, '_blank');
        };


        $scope.goToLoginPage = function () {
            localStorage._OrgBrandImg = $scope.orgBrandImage;
            localStorage._OrgLogoPublic = $scope.orgLogo;
            window.open(baseURL + '/account/#/login?jorgId=' + $scope._orgInfo.OrganizationId, '_blank');
        };


    }]);


})();