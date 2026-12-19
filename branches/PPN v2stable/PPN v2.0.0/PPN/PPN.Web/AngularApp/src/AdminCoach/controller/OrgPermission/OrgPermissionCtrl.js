
(function (module) {

    module.controller('OrgPermissionCtrl', ['$scope', 'API', '$compile', '$window', '$location', '$timeout', 'localStorageService', 'dialogService',
        function ($scope, API, $compile, $window, $location, $timeout, localStorageService, dialogService) {
            var title = "Organization Permission";
            window.document.title = title;

            var _orgId = localStorageService.getOrgId();

            $scope._viewModel = {};
            $scope._viewModel.ListOfGroups = [];
            $scope._viewModel.ModulePermissionLookup = [];
            $scope._viewModel.Title = title;

            $scope._saveGroupModel = {
            };

            var init = function () {
                $scope._saveGroupModel = {
                    GroupId: 0,
                    GroupName: "",
                    IsActive: false,
                };
            }; init();

            $scope._saveGroupModel.IsActive = false;

            $scope._createPermissionGroups = function () {
                global.slideModalShow('#AddUpdateGroupSlider', '.page-header', 'S');
            };

            $scope.AddUpdateGroupSliderCloseBtn = function () {
                global.slideModalShow('#AddUpdateGroupSlider', '.page-header', 'S');
                $('#AddUpdateGroupSlider.popupSlide').removeAttr('size');
            };

            $scope._saveGroupName = function () {
                var objToSave = {
                    OrganizationId: _orgId,
                    GroupId: $scope._saveGroupModel.GroupId,
                    GroupName: $scope._saveGroupModel.GroupName,
                    IsActive: $scope._saveGroupModel.IsActive
                };
                API.post('/OrgPermission/SavePermissionGroup', objToSave).then(function (result) {
                    init();
                    $scope.AddUpdateGroupSliderCloseBtn();
                    getListOfGroups();
                });
            };

            $scope._deletePermissionGroup = function (groupId) {
                dialogService.showDialog('Delete Confirmation', 'Do you want to delete?')
           .then(function () {
               API.delete('/OrgPermission/DeletePermissionGroup/' + _orgId + '/' + groupId).then(function (result) {
                   getListOfGroups();
               });
           });
            };

            $scope._updatePermissionGroup = function (item) {
                angular.copy(item, $scope._saveGroupModel);
                global.slideModalShow('#AddUpdateGroupSlider', '.page-header', 'S');
            };

            var getListOfGroups = function () {
                API.get('/OrgPermission/GetPermissionGroupList/' + _orgId + '/' + 0).then(function (data) {
                    $scope._viewModel.ListOfGroups = data.Data;
                });
            }; getListOfGroups();


            $scope._assignModulesAndPermission = function (item) {
                $scope._viewModel.CurrentGroupName = item.GroupName;
                $scope._viewModel.CurrentGroupId = item.GroupId;
                API.get('/OrgPermission/GetModulePermissionLookupJSON/' + item.GroupId).then(function (data) {
                    angular.copy(data, $scope._viewModel.ModulePermissionLookup);
                    global.slideModalShow('#AssignModulesAndPermissionSlider', '.page-header', 'M');
                });
            };

            $scope._saveAssignGroup = function () {
                var listOfModuleAndPermission = [];
                angular.forEach($scope._viewModel.ModulePermissionLookup, function (item, Key) {
                    var pushObj = {
                        ModuleId: '',
                        PermissionIds: []
                    };
                    pushObj.ModuleId = item.ModuleId
                    angular.forEach(item.Permission, function (itm, Key) {
                        if (itm.IsChecked) {
                            pushObj.PermissionIds.push(itm.PermissionId);
                        }
                    });
                    listOfModuleAndPermission.push(pushObj);
                });
                console.log(JSON.stringify(listOfModuleAndPermission));

                var objToSave = {
                    GroupId: $scope._viewModel.CurrentGroupId,
                    ModulePermissions: listOfModuleAndPermission
                }

                API.post('/OrgPermission/AssignPermissionToGroup', objToSave).then(function (result) {
                    $scope.AssignModulesAndPermissionSliderCloseBtn();
                });

            };




            $scope.AssignModulesAndPermissionSliderCloseBtn = function () {
                global.slideModalShow('#AssignModulesAndPermissionSlider', '.page-header', 'M');
                $('#AssignModulesAndPermissionSlider.popupSlide').removeAttr('size');
            };



        }]);

})(angular.module('AdminCoachModuleSPA'));
