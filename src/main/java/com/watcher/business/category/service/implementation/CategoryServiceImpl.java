package com.watcher.business.category.service.implementation;

import com.watcher.business.category.mapper.CategoryMapper;
import com.watcher.business.category.service.CategoryService;
import com.watcher.business.management.param.MemberCategoryParam;
import com.watcher.business.story.mapper.StoryMapper;
import com.watcher.business.story.param.StoryParam;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import org.json.JSONArray;
import org.json.JSONObject;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;


@Service
public class CategoryServiceImpl implements CategoryService {

  @Autowired
  CategoryMapper categoryMapper;

  @Autowired
  StoryMapper storyMapper;

  @Override
  public List<Map<String, Object>> getListCategory() throws Exception {
    List<Map<String, Object>> list = this.getListCategory(new LinkedHashMap());
    if (list == null) {
      list = new ArrayList<>();
    }

    return list;
  }

  @Override
  public List<Map<String, Object>> getListCategory(LinkedHashMap param) throws Exception {
    List<Map<String, Object>> list = categoryMapper.selectListCategory(param);
    if (list == null) {
      list = new ArrayList<>();
    }

    return list;
  }

  @Override
  public List<Map<String, Object>> getListCategoryMember(LinkedHashMap param) throws Exception {
    List<Map<String, Object>> list = categoryMapper.selectListCategoryMember(param);
    if (list == null) {
      list = new ArrayList<>();
    }

    return list;
  }


  @Override
  public Map<String, Object> getCategoryMember(LinkedHashMap param) throws Exception {
    return categoryMapper.selectCategoryMember(param);
  }

  @Transactional
  @Override
  public String insertOrUpdate(MemberCategoryParam memberCategoryParam) throws Exception {
    JSONObject insertIds = new JSONObject();
    JSONArray jsonArr = new JSONArray(memberCategoryParam.getParamJson());
    // 삭제될 카테고리 ID들을 담을 리스트
    List<String> deletedIds = new ArrayList<>();

    for (int i = 0; i < jsonArr.length(); i++) {
      JSONObject obj = jsonArr.getJSONObject(i);

      MemberCategoryParam itemParam = new MemberCategoryParam();
      itemParam.setCategoryNm(obj.getString("CATEGORY_NM"));
      itemParam.setCategoryComents(obj.optString("CATEGORY_COMENTS", ""));
      itemParam.setShowYn(obj.getString("SHOW_YN"));
      itemParam.setDefalutCategId(String.valueOf(obj.getInt("DEFALUT_CATEG_ID")));
      itemParam.setSort(obj.has("SORT") && !obj.isNull("SORT") ? obj.getInt("SORT") : i);
      itemParam.setRegId(memberCategoryParam.getRegId());
      itemParam.setUptId(memberCategoryParam.getUptId());
      itemParam.setLoginId(memberCategoryParam.getLoginId());

      if (obj.isNull("ID")) {
        categoryMapper.insert(itemParam);
        insertIds.put(String.valueOf(obj.get("TAG_ID")), itemParam.getId());
      } else {
        String currentId = String.valueOf(obj.getInt("ID"));
        String deleteYn = obj.getString("DELETE_YN");

        itemParam.setDeleteYn(deleteYn);
        itemParam.setId(currentId);
        categoryMapper.update(itemParam);

        // 삭제 상태('Y')인 경우 리스트에 ID 추가
        if ("Y".equals(deleteYn)) {
          deletedIds.add(currentId);
        } else {
          StoryParam storyParam = new StoryParam();
          storyParam.setTargetMemberCategoryId(currentId);
          storyParam.setCategoryId(itemParam.getDefalutCategId());
          storyParam.setUptId(itemParam.getUptId());
          storyMapper.updateMemberCategory(storyParam);
        }
      }
    }

    if (!deletedIds.isEmpty()) {
      StoryParam storyParam = new StoryParam();
      storyParam.setUptId(memberCategoryParam.getUptId());
      storyParam.setMemberCategoryIdList(deletedIds);
      storyMapper.updateMemberCategoryToNull(storyParam);
    }

    return insertIds.toString();
  }
}
