
(function (module) {

    module.controller('GroupMemberListCtrl', ['$scope', '$compile', 'API', function ($scope, $compile, API) {

        $scope.orgGroupMemberListInView = [];
        $scope.orgGroupName = "";
        $scope.orgGroupId = 0;
        //$scope.apiUrl = apiURL;

        $scope.defaultUserImage = profileImg = baseURL + "/Content/assets/images/ppn/user.jpg";

        $scope.isAddFromCoachOrgGroupCtrl = false;
        var getGroupMemberList = function (orgGroupId) {
            $scope.orgGroupMemberListInView = [];
            $scope.filterOptions = {
                OrgGroupId: orgGroupId,
                ShowAll: 1
            };
            API.getWithParams('/organization/GetOrgGroupMember', $scope.filterOptions, true).then(function (data) {
                if (data.Data) {
                    $scope.orgGroupMemberListInView = data.Data.GroupMember;
                }
            });
        }
        var parentCrtlFunction = null;

        $scope.$on("OpenGroupMemberListSlider", function (event, data, parentCtrlFun) {
            parentCrtlFunction = parentCtrlFun;
            if (data) {
                $scope.orgGroupName = data.OrgGroupName;
                $scope.orgGroupId = data.OrgGroupId;
                $scope.shortName = data.ShortName;
                getGroupMemberList(data.OrgGroupId);
                if (data.IsAddOrgMember)
                {
                    $scope.isAddFromCoachOrgGroupCtrl = data.IsAddOrgMember;
                }
                global.slideModalShow('#MembersViewSlider', '.page-header', 'M');
            }
            else {
                $scope.orgGroupMemberListInView = [];
            }
        });

        $scope.$on("OpenGroupMemberListRead", function (event, data) {
            getGroupMemberList(data.OrgGroupId);
        });


        $scope.MembersViewSliderCloseBtn = function () {
            global.slideModalShow('#MembersViewSlider', '.page-header', 'M');
            $('#MembersViewSlider.popupSlide').attr('size', '');
        };
        $scope.MembersViewSliderCompExp = function () {
            global.slideModalMinMax('#MembersViewSlider', '.page-header', 'L');
        };

        $scope.allPlayerFromMemberList = function () {
            if (parentCrtlFunction) {
                var item = {};
                item.OrgGroupId = $scope.orgGroupId;
                item.Name = $scope.orgGroupName;
                item.ShortName = $scope.shortName;
                parentCrtlFunction(item);
            }
        };

    }]);

})(angular.module('GroupMemberListModel', []));