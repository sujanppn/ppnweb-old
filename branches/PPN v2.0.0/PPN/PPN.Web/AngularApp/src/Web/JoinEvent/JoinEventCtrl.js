
(function () {

    var getQueryStringValue = function (key) {
        return unescape(window.location.search.replace(new RegExp("^(?:.*[&\\?]" + escape(key).replace(/[\.\+\*]/g, "\\$&") + "(?:\\=([^&]*))?)?.*$", "i"), "$1"));
    };

    var app = angular.module('JoinEventApp', []);
    var baseUrl = $('base').first().attr("href");
    app.constant('baseUrl', baseUrl);

    app.controller('JoinEventCtrl', ['$scope', '$http', function ($scope, $http) {       
        
        $scope._isLoggedIn = localStorage['_Token'] ? true : false;

        $scope.orgBrandImg = '';
        $scope.orgLogoImg = '';
        $scope.eventImg = '';

        $scope._showBrandImg = false;
        var dummyOrgLogoURL = baseURL + '/WebContent/assets/images/logo-sm.png';
        var dummyOrgBrandImageURL = baseURL + '/WebContent/assets/images/slider/Slider3G.jpg';
        $scope._orgInfo = {};

        var UlrValue = getQueryStringValue('confirm');
        var guid = getQueryStringValue('guid');
        var id = getQueryStringValue('iid');

        if (guid != '' && typeof guid != 'undefined' && guid != null) {
            localStorage._EventGuid = guid;
        } else {
            localStorage._EventGuid = '';
        }

        localStorage._JoinToEventMetaId = id;
        $scope.orgBrandImg = '';
        $scope.orgLogoImg = '';

        $scope.goToEventInfoPage = function () {
            if (!$scope._isLoggedIn) {
                return;
            }

            if (localStorage._UserType === 'Coach') {
                window.location = baseURL + "/admin-c#/event/?type=admin-c&eid=" + id;
            }
            else {
                window.location = baseURL + "/user-p#/event/?type=user-p&eid=" + id;
            }
        }
        

        function getOrganizationInfo() {
            if (id && id != '' && typeof id != 'undefined' && id != null && id != 0 && id != '0') {
                $http.get(apiURL + '/OrgPublic/GetInfoByEventId/' + id).then(function (data) {

                    if (data.data) {
                        $scope._orgInfo = data.data.Data;
                        $scope.orgBrandImg = data.data.Data.BrandImage;
                        $scope.orgLogoImg = data.data.Data.ProfilePhoto;
                        $scope.orgName = data.data.Data.OrganizationName;
                        $scope.orgPrimaryColor = data.data.Data.PrimaryColor;
                        $scope.eventImg = data.data.Data.EventImage;
                    }

                    if ($scope.orgLogoImg && $scope.orgLogoImg != '' && $scope.orgLogoImg != null) {
                        $scope.orgLogo = $scope.orgLogoImg;
                    } else {
                        $scope.orgLogo = dummyOrgLogoURL;
                    }

                    if ($scope.orgBrandImg && $scope.orgBrandImg != '' && $scope.orgBrandImg != null) {
                        $scope._showBrandImg = true;
                        $scope.orgBrandImg = $scope.orgBrandImg;
                    }
                    else if ($scope.orgPrimaryColor !== '' && $scope.orgPrimaryColor !== null) {
                        $scope._showBrandImg = false;
                    }
                    else {
                        $scope._showBrandImg = true;
                        $scope.orgBrandImage = dummyOrgBrandImageURL;
                    }

                }, function (r, s) {
                    console.log(r);
                });
            }
        };
        getOrganizationInfo();


        function joinInviteTryOut() {

            if (UlrValue !== null && UlrValue !== "" && UlrValue !== undefined) {

                $.get(apiURL + '/Join/InviteTryOut/' + UlrValue).success(function (r, s) {

                    console.log(r);
                    console.log(s);

                }, function (r, s) {
                    console.log(r);

                });
            }
        };

        joinInviteTryOut();


        $scope.JoinInOrganization = function () {

            localStorage._OrgBrandImg = $scope.orgBrandImg;
            localStorage._OrgLogoPublic = $scope.orgLogo;
			localStorage._JoinToEventMetaId = id;
			var url = baseURL + '/account/#/register?jorgId=' + $scope._orgInfo.OrganizationId + '&' + 'jeventMetaId=' + id;
			location.assign(url);
            //window.open(baseURL + '/account/#/register?jorgId=' + $scope._orgInfo.OrganizationId + '&' + 'jeventMetaId=' + id, '_blank');

        };
        $scope.goToLoginPage = function () {
            localStorage._OrgBrandImg = $scope.orgBrandImage;
            localStorage._OrgLogoPublic = $scope.orgLogo;
			localStorage._JoinToEventMetaId = id;
			var url = baseURL + '/account/#/login?jorgId=' + $scope._orgInfo.OrganizationId + '&' + 'jeventMetaId=' + id;
			location.assign(url);
            //window.open(baseURL + '/account/#/login?jorgId=' + $scope._orgInfo.OrganizationId + '&' + 'jeventMetaId=' + id, '_blank');
        };

    }]);

})();

$(window).load(function () {
    $('#feature').css({ 'min-height': $(window).height() - 78 });

});
$(window).resize(function () {
    $('#feature').css({ 'min-height': $(window).height() - 78 });
});
