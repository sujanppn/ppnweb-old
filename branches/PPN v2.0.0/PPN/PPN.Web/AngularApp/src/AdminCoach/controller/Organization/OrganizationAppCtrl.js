

(function (module) {

    module.controller('OrganizationAppCtrl', ['$scope', 'API', function ($scope, API) {

        var _orgId = 0;
        if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
            _orgId = localStorage['_OrgId'];
        }

        $scope._OrganizationAppList = [];

        $scope._orgAPP = {
            Name: '',
            URL: '',
            ImageURL: '',
            OrganizationId: ''
        };

        var GetOrganizationAppList = function () {
            API.getWithParams('/organization/GetOrganizationAPP/' + _orgId).then(function (data) {
                $scope._OrganizationAppList = [];
                $scope._OrganizationAppList = data.Data;
                $scope.CurOrgId = localStorage['_OrgId'];
            });

        }; GetOrganizationAppList();

        $scope.AddEditOrgAppSlider = function (val) {

            if (typeof val != 'undefined' && val != '' && val != null && val != 0 && val != '0') {
                //edit case
                $scope.Heading = "Edit Organization APP";
                var data = global.getMatchedListByProperty($scope._OrganizationAppList, 'OrganizationAppId', val);
                $scope._orgAPP = data[0];
                $scope.IsParentOrg = localStorage['_IsParentOrg'];
            } else {
                $scope._orgAPP = {};
                $scope.IsParentOrg = localStorage['_IsParentOrg'];
                $scope.Heading = "Add Organization APP";
            }
            global.slideModalShow('#OrganizationAppAddEditSlider', '.page-header', 'S');
        };


        $scope._saveOrgApp = function () {

            $scope._orgAPP.OrganizationId = _orgId;
            API.post('/organization/SaveOrganizationAPP', $scope._orgAPP).then(function (data) {
                $scope.OrganizationAppAddEditSliderCloseBtn();
                GetOrganizationAppList();
                global.getOrganizationAppList();
            });
        };

        $scope.deleteOrgApp = function (organizationAppId) {
            var r = confirm("Are you sure want to delete ?");
            if (r) {
                API.delete('/organization/DeleteOrganizationAPP/' + organizationAppId).then(function (data) {
                    GetOrganizationAppList();
                    global.getOrganizationAppList();
                });
            }
        };

        $scope.OrganizationAppAddEditSliderCloseBtn = function () {
            global.slideModalShow('#OrganizationAppAddEditSlider', '.page-header', 'S');
            $('#OrganizationAppAddEditSlider.popupSlide').attr('size', '');
        };

        $scope.OrganizationAppAddEditSliderCompExp = function () {
            global.slideModalMinMax('#OrganizationAppAddEditSlider', '.page-header', 'S');
        };


    }]);

})(angular.module('AdminCoachModuleSPA'));